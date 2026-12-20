function choice = lookupMCS(selection, snrDB)
% Для промежуточного SNR берём нижний узел. Ниже сетки пропускаем блок.
choice = zeros(numel(snrDB),1);
for i = 1:numel(snrDB)
    row = find(selection.SNR_dB <= snrDB(i), 1, 'last');
    if ~isempty(row)
        choice(i) = selection.Choice(row);
    end
end
end
