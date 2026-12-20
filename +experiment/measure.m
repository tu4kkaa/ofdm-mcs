function stats = measure(cfg, code, snrDB, nFrames)
% Одна строка таблицы содержит результаты трёх MCS при одном SNR.
snrDB = snrDB(:);
frames = repmat(nFrames, size(snrDB));
fails = zeros(numel(snrDB), height(cfg.mcs));
ber = zeros(size(fails));
meanIter = zeros(size(snrDB));
for i = 1:numel(snrDB)
    [errors, it] = experiment.trial(cfg, code, snrDB(i), nFrames);
    % Для BLER достаточно одной ошибки в блоке. Для BER считаем все ошибки.
    fails(i,:) = sum(errors > 0, 1);
    ber(i,:) = sum(errors, 1) / (nFrames*cfg.K);
    meanIter(i) = mean(it);
end
bler = fails / nFrames;
goodput = (1-bler) .* cfg.mcs.Rate_Mbps.';
stats = array2table([snrDB frames fails bler goodput ber meanIter], ...
    'VariableNames', {'SNR_dB','Frames','Fail1','Fail2','Fail3', ...
    'BLER1','BLER2','BLER3','G1_Mbps','G2_Mbps','G3_Mbps', ...
    'BER1','BER2','BER3','MeanIterLDPC'});
end
