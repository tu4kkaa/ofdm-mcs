function llr = qpskLLR(symbols, N0)
% Чередуем I и Q в исходном порядке битов. Положительный LLR указывает на 0.
z = zeros(2*size(symbols,1), size(symbols,2));
z(1:2:end,:) = real(symbols);
z(2:2:end,:) = imag(symbols);
if N0 == 0
    % При нулевом шуме ограничиваем модуль LLR, чтобы не делить на ноль.
    llr = 50 * sign(z);
else
    llr = (2*sqrt(2)/N0) * z;
end
end
