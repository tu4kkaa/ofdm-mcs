function selection = selectMCS(cfg, stats)
% Выбираем максимальную скорость среди MCS с BLER не выше порога.
bler = [stats.BLER1 stats.BLER2 stats.BLER3];
score = [stats.G1_Mbps stats.G2_Mbps stats.G3_Mbps];
score(bler > cfg.blerLimit) = -Inf;
[best, choice] = max(score, [], 2);  % При равенстве выбираем меньший ID.

% Если все режимы исключены, ID 0 обозначает пропуск передачи.
skip = best == -Inf;
choice(skip) = 0;
best(skip) = 0;

names = ["Skip"; cfg.mcs.Name];
selection = stats;
selection.Choice = choice;
selection.Mode = names(choice+1);
selection.SelectedG_Mbps = best;
end
