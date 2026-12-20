function [bySNR, summary] = evaluate(cfg, control, choice)
% Сравниваем четыре стратегии на одних и тех же контрольных кадрах.
assert(isequal(control.SNR_dB,cfg.testSNR(:)) && ...
    all(control.Frames == cfg.testBlocks), 'Неверная контрольная серия.');
choice = choice(:);
n = control.Frames;
assert(numel(choice) == numel(n) && all(ismember(choice, [0; cfg.mcs.ID])));
fixedFail = [control.Fail1 control.Fail2 control.Fail3];

% По умолчанию кадр пропущен. Для выбранной MCS берём её потери и время.
adaptiveFail = n;
timeUs = n * cfg.skipUs;
for m = 1:height(cfg.mcs)
    used = choice == m;
    adaptiveFail(used) = fixedFail(used,m);
    timeUs(used) = n(used) * cfg.mcs.Time_us(m);
end
bySNR = control;
bySNR.Choice = choice;
bySNR.AdaptiveFail = adaptiveFail;
bySNR.Delivered_bits = cfg.K * (n - adaptiveFail);
bySNR.Time_us = timeUs;

% Длины кадров различаются, поэтому скорость считаем по суммарному времени.
total = sum(n);
failed = [sum(fixedFail,1).'; sum(adaptiveFail)];
duration = [total * cfg.mcs.Time_us; sum(timeUs)];
delivered = cfg.K * (total - failed);
summary = table([cfg.mcs.Name; "Adaptive"], failed, failed/total, delivered, ...
    duration, delivered./duration, 'VariableNames', ...
    {'Strategy','Failed','Loss','Delivered_bits','Time_us','Goodput_Mbps'});
end
