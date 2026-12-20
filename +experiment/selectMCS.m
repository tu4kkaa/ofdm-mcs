function selection = selectMCS(cfg, code)
% Строка соответствует SNR, столбец — режиму из cfg.mcs.
fails = zeros(numel(cfg.snrGrid), height(cfg.mcs));
for i = 1:numel(cfg.snrGrid)
    errors = experiment.trial(cfg, code, cfg.snrGrid(i), cfg.trainBlocks);
    fails(i,:) = sum(errors > 0, 1);
end

bler = fails / cfg.trainBlocks;
goodput = (1 - bler) .* cfg.mcs.Rate_Mbps.';

% Выбираем максимум G среди допустимых режимов. ID 0 означает пропуск.
score = goodput;
score(bler > cfg.blerLimit) = -Inf;
[best, choice] = max(score, [], 2);
choice(best == -Inf) = 0;

names = ["Skip"; cfg.mcs.Name];
selection = array2table([cfg.snrGrid fails bler goodput choice], ...
    'VariableNames', {'SNR_dB','Fail1','Fail2','Fail3','BLER1','BLER2','BLER3', ...
    'G1_Mbps','G2_Mbps','G3_Mbps','Choice'});
selection.Mode = names(choice+1);
end
