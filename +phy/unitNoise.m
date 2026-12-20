function noise = unitNoise(nSamples, nFrames)
% Комплексный АБГШ единичной мощности. Дисперсия каждой квадратуры равна 1/2.
noise = (randn(nSamples,nFrames) + 1i*randn(nSamples,nFrames)) / sqrt(2);
end
