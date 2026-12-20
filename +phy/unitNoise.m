function noise = unitNoise(nSamples, nFrames)
%UNITNOISE Комплексный АБГШ единичной мощности до умножения на sqrt(N0).
% Преобразование Бокса — Мюллера. Дисперсия каждой квадратуры равна 1/2.
radius = sqrt(-log(max(rand(nSamples,nFrames), realmin)));
noise = radius .* exp(2i*pi*rand(nSamples,nFrames));
end
