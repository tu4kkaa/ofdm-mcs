function results = runAll(cfg)
% Независимые начальные состояния отделяют оценку BER от выбора и проверки MCS.
previous = rng;
restore = onCleanup(@() rng(previous)); %#ok<NASGU>
code = coding.buildCode(cfg);
results.modes = cfg.mcs;

% Общая часть. Каналы A, B и серия BER.
rng(cfg.seed, 'twister');
[results.channels, results.ber] = experiment.baseline(cfg);

% Пункт 1. По 100 блоков каждого режима без шума.
rng(cfg.seed+1, 'twister');
errors = experiment.trial(cfg, code, Inf, cfg.cleanBlocks);
assert(~any(errors(:)), 'Ошибка MCS без шума.');
results.clean = table(cfg.mcs.ID, repmat(cfg.cleanBlocks,height(cfg.mcs),1), ...
    sum(errors,1).', 'VariableNames', {'ID','Blocks','InfoErrors'});

% Пункты 2–3. Оценки по 300 блокам каждого режима на каждом узле.
rng(cfg.seed+2, 'twister');
gridStats = experiment.measure(cfg, code, cfg.snrGrid, cfg.trainBlocks);
results.selection = experiment.selectMCS(cfg, gridStats);

% Пункты 4–5. Решения фиксируются до генерации контрольных кадров.
choice = experiment.lookupMCS(results.selection, cfg.testSNR);
rng(cfg.seed+3, 'twister');
control = experiment.measure(cfg, code, cfg.testSNR, cfg.testBlocks);
[results.by_snr, results.summary] = experiment.evaluate(cfg, control, choice);
end
