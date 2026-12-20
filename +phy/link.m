function [received, tx] = link(symbols, h, N0, noise, cfg)
% Каждый столбец symbols содержит символы созвездия одного кадра.
N = cfg.N;
bins = cfg.tones(:);

% Один столбец X — один OFDM-символ. Неактивные поднесущие остаются нулевыми.
X = zeros(N, numel(symbols)/numel(bins));
X(bins,:) = reshape(symbols, numel(bins), []);

% Множитель sqrt(N) сохраняет энергию при обратном БПФ.
x = sqrt(N) * ifft(X, N, 1);
x = [x(end-cfg.cp+1:end,:); x];  % Последние отсчёты образуют префикс.

% Фильтруем весь поток, чтобы учесть задержанные копии предыдущего символа.
tx = x(:);
rx = filter(h, 1, tx);
if N0 > 0
    rx = rx + sqrt(N0) * noise(:);
end

% Префикс покрывает задержки лучей. После БПФ делим каждый тон на H[k].
y = reshape(rx, cfg.samplesPerSymbol, []);
Y = fft(y(cfg.cp+1:end,:), N, 1) / sqrt(N);
H = fft(h(:), N, 1);
H = H(:);  % Один коэффициент на строку Y для всех OFDM-символов.
active = Y(bins,:) ./ H(bins,1);
received = reshape(active, size(symbols));
end
