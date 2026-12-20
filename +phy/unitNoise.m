function noise = unitNoise(nSamples, nFrames)
% Дисперсия 1/2 по каждой оси даёт единичную мощность комплексного шума.
noise = (randn(nSamples,nFrames) + 1i*randn(nSamples,nFrames)) / sqrt(2);
end
