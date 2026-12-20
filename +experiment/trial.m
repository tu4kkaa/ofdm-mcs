function errors = trial(cfg, code, snrDB, nFrames)
%TRIAL Сравнить три MCS при одном Es/N0. Результат: кадры x режимы.
% Для каждого кадра одинаковы информационные биты и начало реализации шума.
info = double(rand(cfg.K,nFrames) >= 0.5);
word = coding.encode(info, code);
padding = double(rand(max(cfg.mcs.PadBits),nFrames) >= 0.5);
samples = cfg.mcs.Symbols * cfg.samplesPerSymbol;
noise = phy.unitNoise(max(samples), nFrames);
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
        decoded = coding.decodeNMS(llr, code, cfg);
    else
        decoded = phy.qam_demod(y, M);
    end
    errors(:,m) = sum(decoded ~= info, 1).';
end
end
