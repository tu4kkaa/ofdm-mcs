function ber = qpskBER(ebN0dB)
% Формула qam_ber_theory из семинара 3 при M = 4.
ber = 0.5 * erfc(sqrt(10.^(ebN0dB/10)));
end
