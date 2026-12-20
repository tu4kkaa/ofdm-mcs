function bits = qam_demod(y, M)
% Для I и Q выбираем ближайший уровень и восстанавливаем его код Грея.
k = round(log2(M));
hk = k/2;
L = round(sqrt(M));
[R, C] = size(y);
v = -y(:).' * sqrt(2*(M - 1)/3);  % Отменяем поворот и нормировку.
iI = min(max(round((real(v) + L - 1)/2), 0), L - 1);
iQ = min(max(round((imag(v) + L - 1)/2), 0), L - 1);
gI = bitxor(iI, bitshift(iI, -1));
gQ = bitxor(iQ, bitshift(iQ, -1));
p = 2.^(hk-1:-1:0).';
bits = [rem(floor(gI ./ p), 2); rem(floor(gQ ./ p), 2)];
bits = reshape(bits, k*R, C);
end
