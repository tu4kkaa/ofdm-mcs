function cfg = project_config()
%PROJECT_CONFIG Все параметры базовой модели и эксперимента варианта 7.
root = fileparts(mfilename('fullpath'));
cfg.resultsDir = fullfile(root, 'results');
cfg.tablesDir = fullfile(cfg.resultsDir, 'tables');
cfg.figuresDir = fullfile(cfg.resultsDir, 'figures');
cfg.seed = 71226;

% Нулевая частота соответствует элементу 1 массива MATLAB.
cfg.N = 64;
cfg.cp = 16;
cfg.fs = 20e6;
cfg.tones = mod([-26:-1 1:26], cfg.N) + 1;
cfg.samplesPerSymbol = cfg.N + cfg.cp;
cfg.symbolUs = cfg.samplesPerSymbol * 1e6 / cfg.fs;
cfg.hA = 1;
delays = [0 3 8];
gains = [1 0.5 0.25];
cfg.hB = zeros(max(delays)+1, 1);
cfg.hB(delays+1) = gains / norm(gains);
cfg.ebN0dB = (0:2:10).';
cfg.cleanSymbols = 1000;     % Отдельная проверка каналов A и B
cfg.berBatchSymbols = 1000;  % Биты поступают целыми OFDM-символами
cfg.berTargetErrors = 100;
cfg.berMaxBits = 2e7;

% Communications Toolbox. QC-LDPC по IEEE 802.11-2012, таблица F-1(a).
cfg.K = 324;
cfg.nCode = 648;
cfg.Z = 27;
cfg.matrixFile = fullfile(root, 'data', 'P_648_1_2.txt');
cfg.alpha = 0.75;
cfg.maxIter = 20;

% Вариант 7. Номер MCS совпадает с номером строки в таблице.
cfg.snrGrid = (0:2:20).';
cfg.blerLimit = 0.10;
cfg.trainBlocks = 300;
cfg.cleanBlocks = 100;
cfg.testSNR = [4 10 18];
cfg.testBlocks = 100;          % отдельно для каждого уровня SNR
cfg.skipUs = 28;
ID = (1:3).';
Name = ["QPSK + LDPC"; "QPSK"; "16-QAM"];
Coded = [true; false; false];
BitsPerSymbol = [2; 2; 4];    % бит на один символ созвездия
PayloadBits = [cfg.nCode; cfg.K; cfg.K];
capacity = numel(cfg.tones) * BitsPerSymbol;
Symbols = ceil(PayloadBits ./ capacity);
PadBits = Symbols .* capacity - PayloadBits;
Time_us = Symbols * cfg.symbolUs;
Rate_Mbps = cfg.K ./ Time_us;
cfg.mcs = table(ID, Name, Coded, BitsPerSymbol, PayloadBits, Symbols, ...
    PadBits, Time_us, Rate_Mbps);
end
