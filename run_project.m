% Вариант 7. Адаптивный выбор MCS в системе OFDM.
cfg = project_config();
results = runExperiment(cfg);

fprintf('Без шума в каналах A и B суммарно %d ошибок, в трёх MCS — %d.\n', ...
    sum(results.channels.Errors), sum(results.clean.InfoErrors));
disp('Выбор режима по Es/N0 при ограничении на BLER');
disp(results.selection(:, {'SNR_dB','BLER1','BLER2','BLER3','Mode'}));
disp('Сравнение стратегий на новых кадрах');
disp(results.summary);

outputs.saveResults(cfg, results);
outputs.plotResults(cfg, results);

function results = runExperiment(cfg)
previous = rng;
restore = onCleanup(@() rng(previous)); %#ok<NASGU>
rng(cfg.seed, 'twister');
code = coding.buildCode(cfg);
results.modes = cfg.mcs;

% Общая часть. Проверка каналов без шума и BER в канале A.
[results.channels, results.ber] = experiment.baseline(cfg);

% Вариант 7, п. 1. Передача без шума во всех трёх режимах.
errors = experiment.trial(cfg, code, Inf, cfg.cleanBlocks);
assert(~any(errors(:)), 'Ошибка MCS без шума.');
results.clean = table(cfg.mcs.ID, repmat(cfg.cleanBlocks,height(cfg.mcs),1), ...
    sum(errors,1).', 'VariableNames', {'ID','Blocks','InfoErrors'});

% Пункты 2–3. Измерение BLER и выбор MCS на сетке SNR.
results.selection = experiment.selectMCS(cfg, code);

% Пункты 4–5. Сравнение на одной последовательности новых кадров.
[results.by_snr, results.summary] = experiment.evaluate(cfg, code, results.selection);
end
