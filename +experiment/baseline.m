function [channels, ber] = baseline(cfg)
%BASELINE Проверка каналов A и B, затем серия BER для QPSK в канале A.
n = cfg.baseSymbols;
bits = rand(2*numel(cfg.tones), n) >= 0.5;
symbols = phy.qam_mod(bits, 4);
impulses = {cfg.hA, cfg.hB};
errors = zeros(2,1);
evm = zeros(2,1);
for i = 1:2
    y = phy.link(symbols, impulses{i}, 0, [], cfg);
    errors(i) = nnz(phy.qam_demod(y,4) ~= bits);
    evm(i) = 100 * norm(y(:)-symbols(:)) / norm(symbols(:));
end
channels = table(["A"; "B"], repmat(numel(bits),2,1), errors, ...
    errors/numel(bits), evm, 'VariableNames', ...
    {'Channel','Bits','Errors','BER','EVM_pct'});
assert(all(errors == 0), 'Ошибка OFDM без шума.');

gamma = 10.^(cfg.ebN0dB/10);
errors = zeros(size(gamma));
for i = 1:numel(gamma)
    % Eb = Es/2 на активной поднесущей для сравнения с теорией QPSK.
    N0 = 0.5/gamma(i);
    noise = phy.unitNoise(cfg.samplesPerSymbol, n);
    y = phy.link(symbols, cfg.hA, N0, noise, cfg);
    errors(i) = nnz(phy.qam_demod(y,4) ~= bits);
end
theory = phy.qpskBER(cfg.ebN0dB);
[lo, hi] = wilsonInterval(errors, numel(bits));
ber = table(cfg.ebN0dB, repmat(numel(bits),numel(gamma),1), errors, ...
    errors/numel(bits), theory, lo, hi, 'VariableNames', ...
    {'EbN0_dB','Bits','Errors','BER','Theory','Lower95','Upper95'});
end

function [lo, hi] = wilsonInterval(errors, N)
% 95%-й интервал Уилсона для BER, семинар 1.
p = errors / N;
z = 1.95996398454005;
denom = 1 + z^2/N;
center = (p + z^2/(2*N)) / denom;
half = (z/denom) * sqrt(p.*(1-p)/N + z^2/(4*N^2));
lo = max(0,center-half);
hi = min(1,center+half);
lo(errors == 0) = 0;
hi(errors == N) = 1;
end
