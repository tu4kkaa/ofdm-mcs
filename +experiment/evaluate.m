function [bySNR, summary] = evaluate(cfg, code, selection)
% Для каждого SNR все стратегии используют одни и те же новые кадры.
snr = cfg.testSNR(:);
n = cfg.testBlocks;
choice = zeros(size(snr));
fixedFail = zeros(numel(snr), height(cfg.mcs));

% По умолчанию блок пропущен. Интервал занят, доставленных битов нет.
adaptiveFail = n * ones(size(snr));
timeUs = n * cfg.skipUs * ones(size(snr));
for i = 1:numel(snr)
    % При промежуточном SNR берём ближайшую меньшую точку сетки.
    row = find(selection.SNR_dB <= snr(i), 1, 'last');
    if ~isempty(row)
        choice(i) = selection.Choice(row);
    end
    errors = experiment.trial(cfg, code, snr(i), n);
    fixedFail(i,:) = sum(errors > 0, 1);
    m = choice(i);
    if m > 0
        adaptiveFail(i) = fixedFail(i,m);
        timeUs(i) = n * cfg.mcs.Time_us(m);
    end
end

bits = cfg.K * (n - adaptiveFail);
bySNR = array2table([snr n*ones(size(snr)) choice fixedFail adaptiveFail bits timeUs], ...
    'VariableNames', {'SNR_dB','Frames','Choice','Fail1','Fail2','Fail3', ...
    'AdaptiveFail','Delivered_bits','Time_us'});

% При разных длинах кадров делим суммарное число битов на суммарное время.
total = n * numel(snr);
failed = [sum(fixedFail,1).'; sum(adaptiveFail)];
duration = [total * cfg.mcs.Time_us; sum(timeUs)];
delivered = cfg.K * (total - failed);
summary = table([cfg.mcs.Name; "Adaptive"], failed, failed/total, delivered, ...
    duration, delivered./duration, 'VariableNames', ...
    {'Strategy','Failed','Loss','Delivered_bits','Time_us','Goodput_Mbps'});
end
