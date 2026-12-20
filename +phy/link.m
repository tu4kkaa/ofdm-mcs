function [received, tx] = link(symbols, h, N0, noise, cfg)
% Один столбец symbols содержит один кадр из целого числа OFDM-символов.
% Передатчик и приёмник основаны на ofdm_mod и ofdm_demod семинара 3.
N = cfg.N;
bins = cfg.tones(:);
X = zeros(N, numel(symbols)/numel(bins));
X(bins,:) = reshape(symbols, numel(bins), []);
x = sqrt(N) * ifft(X, N, 1);
x = [x(end-cfg.cp+1:end,:); x];

% Канал обрабатывает непрерывный поток без сброса на стыках символов.
tx = x(:);
rx = filter(h, 1, tx);
if N0 > 0
    rx = rx + sqrt(N0) * noise(:);
end

% Снимаем CP, выполняем БПФ и эквализацию на активных поднесущих.
y = reshape(rx, cfg.samplesPerSymbol, []);
Y = fft(y(cfg.cp+1:end,:), N, 1) / sqrt(N);
H = fft(h(:), N, 1);
H = H(:);  % Один коэффициент на строку Y даже в канале A с h = 1.
active = Y(bins,:) ./ H(bins,1);
received = reshape(active, size(symbols));
end
