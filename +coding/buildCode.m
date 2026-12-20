function code = buildCode(cfg)
%BUILDCODE Матрица H и систематический кодер QC-LDPC (648,324).
P = load(cfg.matrixFile, '-ascii');
Z = cfg.Z;
K = cfg.K;
assert(isequal(size(P)*Z, [cfg.nCode-K cfg.nCode]));
assert(all(P(:) == fix(P(:)) & P(:) >= -1 & P(:) < Z));
code.K = K;
code.layers = cell(size(P,1),1);
H = false(cfg.nCode-K, cfg.nCode);

for r = 1:size(P,1)
    % При сдвиге I вправо на s единица строки t стоит в столбце (t+s) mod Z.
    j = find(P(r,:) >= 0);
    indices = Z*(j-1) + mod((0:Z-1).' + P(r,j), Z) + 1;
    code.layers{r} = indices;
    for t = 1:Z
        H((r-1)*Z+t, indices(t,:)) = true;
    end
end
code.H = sparse(double(H));

% H = [A B]. Для [u; p] с нулевым синдромом B*p = A*u над GF(2).
% Метод Гаусса — Жордана преобразует [B A] в [I F], тогда p = F*u.
M = [H(:,K+1:end) H(:,1:K)];
n = size(H,1);
for k = 1:n
    pivot = find(M(k:end,k), 1) + k - 1;
    assert(~isempty(pivot), 'Необратимый проверочный блок.');
    if pivot ~= k
        M([k pivot],:) = M([pivot k],:);
    end
    rows = M(:,k);
    rows(k) = false;
    if any(rows)
        M(rows,:) = xor(M(rows,:), M(k,:));
    end
end
code.F = double(M(:,n+1:end));
end
