function [errors, iterations] = trial(cfg, code, snrDB, nFrames)
% Строка errors соответствует кадру, столбец — режиму. iterations относится к LDPC.
% Для каждого кадра одинаковы информационные биты и начало реализации шума.
info = double(rand(cfg.K,nFrames) >= 0.5);
% Один столбец — один блок. Кодер добавляет к 324 битам 324 проверочных.
word = ldpcEncode(info, code.encoder);
if isinf(snrDB)
    H = double(code.encoder.ParityCheckMatrix);
    assert(~any(mod(H * word, 2), 'all'), 'Ненулевой синдром при передаче.');
end
padding = double(rand(max(cfg.mcs.PadBits),nFrames) >= 0.5);
samples = cfg.mcs.Symbols * cfg.samplesPerSymbol;
if isinf(snrDB)
    noise = zeros(max(samples), nFrames);
else
    noise = phy.unitNoise(max(samples), nFrames);
end
N0 = 10^(-snrDB/10);          % Es=1, без множителя скорости кода
errors = zeros(nFrames, height(cfg.mcs));
for m = 1:height(cfg.mcs)
    mode = cfg.mcs(m,:);
    if mode.Coded
        payload = word;
    else
        payload = info;
    end
    tx = [payload; padding(1:mode.PadBits,:)];
    M = 2^mode.BitsPerSymbol;
    x = phy.qam_mod(tx, M);
    y = phy.link(x, cfg.hA, N0, noise(1:samples(m),:), cfg);

    % Отсекаем заполнение до вычисления LLR и до жёстких решений.
    useful = mode.PayloadBits / mode.BitsPerSymbol;
    y = y(1:useful,:);
    if mode.Coded
        llr = phy.qpskLLR(y, N0);
        % По 648 мягких решений на столбец. Возвращаем 324 бита данных.
        [decoded, it] = ldpcDecode(llr, code.decoder, cfg.maxIter, ...
            'MinSumScalingFactor', cfg.alpha, 'Termination', 'early', ...
            'DecisionType', 'hard', 'OutputFormat', 'info');
        iterations = double(it(:));
    else
        decoded = phy.qam_demod(y, M);
    end
    assert(isequal(size(decoded),size(info)), 'Не совпадают размеры блоков.');
    errors(:,m) = sum(double(decoded) ~= info, 1).';
end
end
