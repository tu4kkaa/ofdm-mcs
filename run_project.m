% Вариант 7. Проверка OFDM и выбор MCS по отношению Es/N0.
cfg = project_config();
results = experiment.runAll(cfg);

fprintf('Без шума в каналах A и B суммарно %d ошибок, в трёх MCS — %d.\n', ...
    sum(results.channels.Errors), sum(results.clean.InfoErrors));
disp('Выбор MCS по Es/N0 и среднее число итераций LDPC');
disp(results.selection(:,{'SNR_dB','BLER1','BLER2','BLER3','MeanIterLDPC','Mode'}));
fprintf('Сравнение стратегий на %d новых кадрах\n', sum(results.by_snr.Frames));
disp(results.summary);

outputs.plotResults(cfg, results);
outputs.saveResults(cfg, results);
fprintf('Графики и таблицы сохранены в %s\n', cfg.resultsDir);
