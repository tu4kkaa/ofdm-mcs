function results = runAll(cfg)
% Отдельные настройки генератора исключают влияние длины серии BER на выбор MCS.
previous = rng;
restore = onCleanup(@() rng(previous)); %#ok<NASGU>
code = coding.buildCode(cfg);
results.modes = cfg.mcs;

% Каналы A и B без шума, затем BER в канале A с шумом.
rng(cfg.seed, 'twister');
[results.channels, results.ber] = experiment.baseline(cfg);

% Бесконечное Es/N0 соответствует передаче без шума.
rng(cfg.seed+1, 'twister');
errors = experiment.trial(cfg, code, Inf, cfg.cleanBlocks);
assert(~any(errors(:)), 'Ошибка MCS без шума.');
results.clean = table(cfg.mcs.ID, repmat(cfg.cleanBlocks,height(cfg.mcs),1), ...
    sum(errors,1).', 'VariableNames', {'ID','Blocks','InfoErrors'});

% Строим таблицу выбора MCS по измеренным BLER и скорости.
rng(cfg.seed+2, 'twister');
gridStats = experiment.measure(cfg, code, cfg.snrGrid, cfg.trainBlocks);
results.selection = experiment.selectMCS(cfg, gridStats);

% Фиксируем выбор до генерации контрольных кадров.
choice = experiment.lookupMCS(results.selection, cfg.testSNR);
rng(cfg.seed+3, 'twister');
control = experiment.measure(cfg, code, cfg.testSNR, cfg.testBlocks);
[results.by_snr, results.summary] = experiment.evaluate(cfg, control, choice);
end
