function selection = selectMCS(cfg, stats)
% Ровно 10% потерь допустимы. При равной скорости выбираем меньший ID.
bler = [stats.BLER1 stats.BLER2 stats.BLER3];
score = [stats.G1_Mbps stats.G2_Mbps stats.G3_Mbps];
score(bler > cfg.blerLimit) = -Inf;
[best, choice] = max(score, [], 2);
skip = best == -Inf;
choice(skip) = 0;
best(skip) = 0;

names = ["Skip"; cfg.mcs.Name];
selection = stats;
selection.Choice = choice;
selection.Mode = names(choice+1);
selection.SelectedG_Mbps = best;
end
