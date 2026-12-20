function cfg = project_config()
% Параметры OFDM, каналов и трёх режимов передачи.
root = fileparts(mfilename('fullpath'));
cfg.resultsDir = fullfile(root, 'results');
cfg.tablesDir = fullfile(cfg.resultsDir, 'tables');
cfg.figuresDir = fullfile(cfg.resultsDir, 'figures');
cfg.seed = 71226;

cfg.N = 64;      % Размер БПФ
cfg.cp = 16;     % Длина префикса в отсчётах
cfg.fs = 20e6;   % Частота дискретизации, Гц
% Нулевая частота имеет индекс 1. Отрицательные тоны идут в конце массива.
cfg.tones = mod([-26:-1 1:26], cfg.N) + 1;
cfg.samplesPerSymbol = cfg.N + cfg.cp;
cfg.symbolUs = cfg.samplesPerSymbol * 1e6 / cfg.fs;

cfg.hA = 1;  % Канал A без изменения амплитуды и фазы
% В канале B суммарная мощность трёх лучей равна единице.
delays = [0 3 8];
gains = [1 0.5 0.25];
cfg.hB = zeros(max(delays)+1, 1);
cfg.hB(delays+1) = gains / norm(gains);

% Оценка BER для QPSK в канале A.
cfg.ebN0dB = (0:2:10).';
cfg.cleanSymbols = 1000;     % OFDM-символов без шума на канал
cfg.berBatchSymbols = 1000;  % OFDM-символов в одном пакете
cfg.berTargetErrors = 100;   % Целевое число ошибок на точку
cfg.berMaxBits = 2e7;        % Предел числа битов на точку

% QC-LDPC 1/2 по IEEE 802.11-2012, таблица F-1(a).
cfg.K = 324;      % Информационных битов в блоке
cfg.nCode = 648;  % Битов в кодовом слове
cfg.Z = 27;       % Размер циклического блока матрицы H
cfg.matrixFile = fullfile(root, 'data', 'P_648_1_2.txt');
cfg.alpha = 0.75; % Коэффициент Normalized Min-Sum
cfg.maxIter = 20;

% Сетка Es/N0 и контрольные значения в дБ.
cfg.snrGrid = (0:2:20).';
cfg.blerLimit = 0.10;   % Максимально допустимая доля потерь
cfg.trainBlocks = 300;  % Блоков на режим в каждой точке сетки
cfg.cleanBlocks = 100;  % Блоков на режим без шума
cfg.testSNR = [4 10 18];
cfg.testBlocks = 100;   % Новых кадров на каждый контрольный SNR
cfg.skipUs = 28;        % Время пропуска одного кадра, мкс

% ID режима совпадает с номером строки таблицы.
ID = (1:3).';
Name = ["QPSK + LDPC"; "QPSK"; "16-QAM"];
Coded = [true; false; false];
BitsPerSymbol = [2; 2; 4];  % Битов на символ созвездия
PayloadBits = [cfg.nCode; cfg.K; cfg.K];

% Свободные позиции последнего OFDM-символа занимают случайные биты.
capacity = numel(cfg.tones) * BitsPerSymbol;
Symbols = ceil(PayloadBits ./ capacity);
PadBits = Symbols .* capacity - PayloadBits;
Time_us = Symbols * cfg.symbolUs;
Rate_Mbps = cfg.K ./ Time_us;
cfg.mcs = table(ID, Name, Coded, BitsPerSymbol, PayloadBits, Symbols, ...
    PadBits, Time_us, Rate_Mbps);
end
