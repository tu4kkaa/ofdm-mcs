function tests = test_project
% Запуск из корня проекта — assertSuccess(runtests('tests')).
tests = functiontests(localfunctions);
end

function setup(tc)
old = rng;
tc.addTeardown(@rng, old);
rng(7,'twister');
end

function testConstellationsAndLLR(tc)
for M = [4 16]
    bits = (dec2bin(0:M-1,log2(M)) - '0').';
    x = phy.qam_mod(bits,M);
    verifyEqual(tc, mean(abs(x).^2), 1, 'AbsTol',1e-12);
    verifyEqual(tc, phy.qam_demod(x,M), bits);
end
% Соседние уровни I различаются одним битом кода Грея.
verifyEqual(tc,real(x([1 5 13 9]))*sqrt(10),[3 1 -1 -3],'AbsTol',1e-12);
verifyEqual(tc,phy.qpskLLR([1+1i; -1+1i],1), ...
    2*sqrt(2)*[1;1;-1;1],'AbsTol',1e-12);
verifyTrue(tc,all(isfinite(phy.qpskLLR([1+1i; -1+1i],0))));
end

function testPrefixAndChannel(tc)
cfg = project_config();
x = phy.qam_mod(rand(104,5) > 0.5,4);
for h = {cfg.hA,cfg.hB}
    [y,tx] = phy.link(x,h{1},0,[],cfg);
    blocks = reshape(tx,cfg.samplesPerSymbol,[]);
    verifyEqual(tc, blocks(1:cfg.cp,:), blocks(end-cfg.cp+1:end,:));
    verifyEqual(tc, y, x, 'AbsTol',1e-12);
end
z = phy.unitNoise(100000,1);
verifyEqual(tc,mean(abs(z).^2),1,'AbsTol',0.03);
end

function testLDPCAndFrames(tc)
cfg = project_config();
verifyEqual(tc,cfg.mcs.Symbols,[7;4;2]);
verifyEqual(tc,cfg.mcs.PadBits,[80;92;92]);
verifyEqual(tc,cfg.mcs.Time_us,[28;16;8],'AbsTol',1e-12);
code = coding.buildCode(cfg);
verifySize(tc,code.encoder.ParityCheckMatrix,[324 648]);
[errors,it] = experiment.trial(cfg,code,Inf,8);
verifyEqual(tc,errors,zeros(8,3));
verifySize(tc,it,[8 1]);
verifyTrue(tc,all(it >= 1 & it <= cfg.maxIter));

% Перестановка меняет только порядок столбцов ошибок.
state = rng;
[errors,it] = experiment.trial(cfg,code,2,8);
order = [2 3 1];
cfg.mcs = cfg.mcs(order,:);
rng(state);
[reordered,itLast] = experiment.trial(cfg,code,2,8);
verifyEqual(tc,reordered,errors(:,order));
verifyEqual(tc,itLast,it);

cfg.mcs = cfg.mcs(~cfg.mcs.Coded,:);
[~,noLDPC] = experiment.trial(cfg,[],Inf,8);
verifyEqual(tc,isnan(noLDPC),true(8,1));
end

function testThresholdAndLookup(tc)
cfg = project_config();
b = [1 1 1; 0 0.21 1; 0 0.10 0.11; 0 0 0.04];
g = (1-b) .* cfg.mcs.Rate_Mbps.';
stats = array2table([(0:2:6).' b g], 'VariableNames', ...
    {'SNR_dB','BLER1','BLER2','BLER3','G1_Mbps','G2_Mbps','G3_Mbps'});
sel = experiment.selectMCS(cfg,stats);
verifyEqual(tc,sel.Choice,[0;1;2;3]);
verifyEqual(tc,sel.SelectedG_Mbps(1),0);
verifyEqual(tc,experiment.lookupMCS(sel,[-1 1 2 3.9 4 5.9 8]),[0;0;1;1;2;2;3]);
end

function testControlAndSkip(tc)
cfg = project_config();
% Задаём известные потери, чтобы проверить расчёт скорости и учёт пропусков.
control = array2table([4 100 0 100 100; 10 100 0 21 100; 18 100 0 0 4], ...
    'VariableNames',{'SNR_dB','Frames','Fail1','Fail2','Fail3'});
[rows,t] = experiment.evaluate(cfg,control,[1;1;3]);
verifyEqual(tc,t.Failed,[0;121;204;4]);
verifyEqual(tc,t.Goodput_Mbps(end),95904/6400,'AbsTol',1e-12);
verifyEqual(tc,sum(rows.Time_us),t.Time_us(end));
[rows,t] = experiment.evaluate(cfg,control,[0;0;0]);
verifyEqual(tc,sum(rows.Delivered_bits),0);
verifyEqual(tc,t.Time_us(end),300*28);
verifyEqual(tc,t.Loss(end),1);
end

function testShortExperiment(tc)
cfg = project_config();
cfg.cleanSymbols = 10;
cfg.cleanBlocks = 4;
cfg.trainBlocks = 9;
cfg.testBlocks = 5;
cfg.berBatchSymbols = 9;
cfg.berMaxBits = 104*13;
cfg.berTargetErrors = 2000;
before = rng;
a = experiment.runAll(cfg);
after = rng;
verifyEqual(tc,after,before);
verifyEqual(tc,a.ber.Bits,104*13*ones(6,1));
verifyTrue(tc,all(a.ber.Lower95 <= a.ber.BER & a.ber.BER <= a.ber.Upper95));
verifyEqual(tc,sum(a.by_snr.Frames),15);
verifyEqual(tc,a.summary.Delivered_bits,(15 - a.summary.Failed)*cfg.K);
cfg.berTargetErrors = 1;
b = experiment.runAll(cfg);
verifyEqual(tc,b.selection,a.selection);
verifyEqual(tc,b.summary,a.summary);
end
