function saveResults(cfg, results)
% Сохраняем таблицы, параметры запуска и сводку результатов.
if ~isfolder(cfg.tablesDir)
    mkdir(cfg.tablesDir);
end
names = fieldnames(results);
for i = 1:numel(names)
    name = names{i};
    writetable(results.(name), fullfile(cfg.tablesDir, [name '.csv']));
end
products = ver;
comm = products(strcmp({products.Name},'Communications Toolbox'));
environment = ['MATLAB ' version ' · Communications Toolbox'];
if ~isempty(comm)
    environment = [environment ' ' comm(1).Version];
end
% В MAT-файле храним саму матрицу P, без локальных путей.
params = rmfield(cfg,{'resultsDir','tablesDir','figuresDir','matrixFile'});
params.P = load(cfg.matrixFile,'-ascii');
save(fullfile(cfg.resultsDir,'results.mat'),'params','results','environment');
writeSummary(cfg, results, environment);
end

function writeSummary(cfg, results, environment)
file = fullfile(cfg.resultsDir,'README.md');
fid = fopen(file,'w','n','UTF-8');
assert(fid ~= -1, 'Не удалось создать файл %s.', file);
cleanup = onCleanup(@() fclose(fid)); %#ok<NASGU>
t = results.summary;
n = sum(results.by_snr.Frames);
fprintf(fid, '# Вариант 7. Результаты моделирования\n\n%s · seed %d\n\n', environment, cfg.seed);
fprintf(fid, 'QC-LDPC (%d, %d), Normalized Min-Sum, α = %.2f, до %d итераций.\n\n', ...
    cfg.nCode, cfg.K, cfg.alpha, cfg.maxIter);
fprintf(fid, 'Без шума в каналах A и B получено %d ошибок, в трёх MCS — %d.\n\n', ...
    sum(results.channels.Errors), sum(results.clean.InfoErrors));
fprintf(fid, '## Сравнение на %d новых кадрах\n\n', n);
fprintf(fid, '| Стратегия | Потеряно | Потери, %% | Доставлено бит | Время, мкс | Скорость, Мбит/с |\n');
fprintf(fid, '|---|---:|---:|---:|---:|---:|\n');
for i = 1:height(t)
    fprintf(fid, '| %s | %d | %.3f | %d | %d | %.4f |\n', char(t.Strategy(i)), ...
        t.Failed(i), 100*t.Loss(i), t.Delivered_bits(i), t.Time_us(i), t.Goodput_Mbps(i));
end
[best, id] = max(t.Goodput_Mbps(1:end-1));
if best > 0
    delta = 100*(t.Goodput_Mbps(end)/best - 1);
    fprintf(fid, '\nИзменение скорости адаптации относительно лучшего по скорости фиксированного режима (%s) составило %+.2f%%.\n', ...
        char(t.Strategy(id)), delta);
end
fprintf(fid, '\n[Выбор MCS и итерации](tables/selection.csv) · [Новые кадры](tables/by_snr.csv) · [Итог](tables/summary.csv)\n\n');
fprintf(fid, '![BER QPSK](figures/ber.png)\n\n![BLER трёх MCS](figures/bler.png)\n\n');
fprintf(fid, '![Скорости и выбор MCS](figures/goodput.png)\n\n![Сравнение стратегий](figures/strategies.png)\n');
end
