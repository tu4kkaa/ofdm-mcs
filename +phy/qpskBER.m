function ber = qpskBER(ebN0dB)
% Теоретическая BER для QPSK в канале с АБГШ. Входное Eb/N0 задано в дБ.
ber = 0.5 * erfc(sqrt(10.^(ebN0dB/10)));
end
