function llr = qpskLLR(symbols, N0)
% Порядок I1, Q1, I2, Q2, ... Положительный LLR соответствует биту 0.
z = zeros(2*size(symbols,1), size(symbols,2));
z(1:2:end,:) = real(symbols);
z(2:2:end,:) = imag(symbols);
if N0 == 0
    llr = 50 * sign(z);
else
    llr = (2*sqrt(2)/N0) * z;
end
end
