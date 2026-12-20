function [channels, ber] = baseline(cfg)
% Проверка обоих каналов без шума и оценка BER в канале A.
n = cfg.cleanSymbols;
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

% Символ QPSK несёт два бита, поэтому при Es = 1 энергия бита Eb = 0,5.
db = cfg.ebN0dB(:);
bitsPerSymbol = 2*numel(cfg.tones);
maxSymbols = floor(cfg.berMaxBits / bitsPerSymbol);
assert(maxSymbols > 0 && cfg.berBatchSymbols > 0 && cfg.berTargetErrors > 0);
errors = zeros(size(db));
count = zeros(size(db));
for i = 1:numel(db)
    N0 = 0.5 / 10^(db(i)/10);
    used = 0;
    while errors(i) < cfg.berTargetErrors && used < maxSymbols
        batch = min(cfg.berBatchSymbols, maxSymbols-used);
        data = rand(bitsPerSymbol,batch) >= 0.5;
        noise = phy.unitNoise(cfg.samplesPerSymbol, batch);
        y = phy.link(phy.qam_mod(data,4), cfg.hA, N0, noise, cfg);
        errors(i) = errors(i) + nnz(phy.qam_demod(y,4) ~= data);
        used = used + batch;
    end
    count(i) = used * bitsPerSymbol;
end
[lo, hi] = wilsonInterval(errors, count);
ber = table(db, count, errors, errors./count, phy.qpskBER(db), lo, hi, ...
    'VariableNames', {'EbN0_dB','Bits','Errors','BER','Theory','Lower95','Upper95'});
end

function [lo, hi] = wilsonInterval(errors, n)
% Границы 95%-го интервала Уилсона для доли ошибочных битов.
p = errors ./ n;
z = 1.95996398454005;
denom = 1 + z^2 ./ n;
center = (p + z^2 ./ (2*n)) ./ denom;
half = z ./ denom .* sqrt(p.*(1-p)./n + z^2 ./ (4*n.^2));
lo = max(0,center-half);
hi = min(1,center+half);
lo(errors == 0) = 0;
hi(errors == n) = 1;
end
