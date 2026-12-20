function saveResults(cfg, results)
% Каждой таблице в results соответствует одноимённый CSV.
if ~isfolder(cfg.tablesDir)
    mkdir(cfg.tablesDir);
end
names = fieldnames(results);
for i = 1:numel(names)
    name = names{i};
    writetable(results.(name), fullfile(cfg.tablesDir, [name '.csv']));
end
end
