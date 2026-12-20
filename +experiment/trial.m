function [errors, iterations] = trial(cfg, code, snrDB, nFrames)
% errors(i,m) — число ошибочных битов в кадре i для режима m.
% Все режимы передают одни и те же блоки. Каждый столбец info — один блок.
info = double(rand(cfg.K,nFrames) >= 0.5);
padding = double(rand(max(cfg.mcs.PadBits),nFrames) >= 0.5);
samples = cfg.mcs.Symbols * cfg.samplesPerSymbol;
if isinf(snrDB)
    noise = zeros(max(samples), nFrames);
else
    % Для коротких кадров используем начало той же реализации шума.
    noise = phy.unitNoise(max(samples), nFrames);
end
N0 = 10^(-snrDB/10);  % При Es = 1 мощность шума одинакова для всех MCS.
errors = zeros(nFrames, height(cfg.mcs));
iterations = nan(nFrames, 1);  % Без LDPC число итераций не определено.
for m = 1:height(cfg.mcs)
    mode = cfg.mcs(m,:);
    if mode.Coded
        payload = ldpcEncode(info, code.encoder);
        if isinf(snrDB)
            H = double(code.encoder.ParityCheckMatrix);
            assert(~any(mod(H * payload, 2), 'all'), 'Ненулевой синдром при передаче.');
        end
    else
        payload = info;
    end
    tx = [payload; padding(1:mode.PadBits,:)];
    M = 2^mode.BitsPerSymbol;
    x = phy.qam_mod(tx, M);
    y = phy.link(x, cfg.hA, N0, noise(1:samples(m),:), cfg);

    % Заполнение занимает целые символы созвездия в конце кадра.
    useful = mode.PayloadBits / mode.BitsPerSymbol;
    y = y(1:useful,:);
    if mode.Coded
        llr = phy.qpskLLR(y, N0);
        % Из 648 LLR декодер восстанавливает 324 информационных бита.
        [decoded, it] = ldpcDecode(llr, code.decoder, cfg.maxIter, ...
            'MinSumScalingFactor', cfg.alpha, 'Termination', 'early', ...
            'DecisionType', 'hard', 'OutputFormat', 'info');
        iterations(:) = it(:);
    else
        decoded = phy.qam_demod(y, M);
    end
    assert(isequal(size(decoded),size(info)), 'Не совпадают размеры блоков.');
    errors(:,m) = sum(double(decoded) ~= info, 1).';
end
end
