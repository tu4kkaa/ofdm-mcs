function s = qam_mod(bits, M)
% QPSK и 16-QAM с кодом Грея и средней энергией символа Es = 1.
k = round(log2(M));
hk = k/2;
L = round(sqrt(M));
[kr, C] = size(bits);
R = kr / k;
B = reshape(double(bits), k, R*C);
w = 2.^(hk-1:-1:0);
% Первая половина битов задаёт координату I, вторая — Q.
gI = w * B(1:hk, :);
gQ = w * B(hk+1:end, :);
lvI = 2*gray2bin(gI) - (L - 1);
lvQ = 2*gray2bin(gQ) - (L - 1);
s = (lvI + 1j*lvQ) / sqrt(2*(M - 1)/3);
% Поворот на 180° задаёт положительную координату для бита 0 в QPSK.
s = -reshape(s, R, C);
end

function i = gray2bin(g)
% Индекс амплитудного уровня по коду Грея.
i = g;
sh = bitshift(g, -1);
while any(sh(:))
    i = bitxor(i, sh);
    sh = bitshift(sh, -1);
end
end
