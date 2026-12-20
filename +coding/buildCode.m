function code = buildCode(cfg)
% Кодер и декодер используют одну проверочную матрицу H.
if isempty(which('ldpcQuasiCyclicMatrix'))
    error('OFDM:MissingToolbox', ...
        'Для LDPC нужен MATLAB R2021b или новее с Communications Toolbox.');
end

P = load(cfg.matrixFile, '-ascii');
assert(isequal(size(P), [12 24]), 'Ожидается матрица сдвигов 12 x 24.');
% В P число -1 задаёт нулевой блок, остальные числа — сдвиг единичной матрицы.
H = ldpcQuasiCyclicMatrix(cfg.Z, P);
code.encoder = ldpcEncoderConfig(H);
code.decoder = ldpcDecoderConfig(H, 'norm-min-sum');

assert(code.encoder.BlockLength == cfg.nCode && ...
    code.encoder.NumInformationBits == cfg.K, 'Неверные параметры QC-LDPC.');
end
