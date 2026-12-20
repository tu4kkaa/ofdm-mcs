function plotResults(cfg, results)
%PLOTRESULTS Построить три рисунка и сохранить PNG текущего запуска.
if ~isfolder(cfg.figuresDir)
    mkdir(cfg.figuresDir);
end
colors = [0.00 0.46 0.41; 0.15 0.35 0.73; 0.78 0.30 0.09; 0.10 0.19 0.30];
plotBER(cfg, results.ber, colors);
plotBLER(cfg, results.selection, colors);
plotComparison(cfg, results.summary, colors);
end

function plotBER(cfg, data, colors)
f = figure('Name','QPSK BER','Visible','on','Position',[60 60 850 470]);
ax = axes('Parent',f);
db = linspace(min(data.EbN0_dB),max(data.EbN0_dB),201);
semilogy(ax, db, phy.qpskBER(db),'Color',colors(2,:), ...
    'LineWidth',1.8,'DisplayName','Теория QPSK');
hold(ax,'on');
% На логарифмической оси при нуле ошибок показываем верхнюю границу.
measured = data.Errors > 0;
if any(measured)
    p = data.BER(measured);
    errorbar(ax, data.EbN0_dB(measured), p, max(0,p-data.Lower95(measured)), ...
        max(0,data.Upper95(measured)-p), 'o', 'Color',colors(3,:), ...
        'MarkerSize',7, 'MarkerFaceColor','w', 'LineStyle','none', ...
        'LineWidth',1.5,'DisplayName','OFDM, 95%-й интервал Уилсона');
end
if any(~measured)
    semilogy(ax,data.EbN0_dB(~measured),data.Upper95(~measured),'v', ...
        'Color',colors(3,:),'MarkerSize',8,'LineWidth',1.5, ...
        'DisplayName','Верхняя граница при 0 ошибках');
end
grid(ax,'on');
xticks(ax,data.EbN0_dB.');
xlabel(ax,'E_b/N_0, дБ'); ylabel(ax,'BER');
title(ax,'QPSK в канале A');
legend(ax,'Location','southwest');
exportgraphics(ax, fullfile(cfg.figuresDir, 'ber.png'), 'Resolution', 180);
end

function plotBLER(cfg, data, colors)
f = figure('Name','MCS BLER','Visible','on','Position',[90 90 920 470]);
ax = axes('Parent',f);
values = [data.BLER1 data.BLER2 data.BLER3];
marks = {'-o','--s','-.^'};
hold(ax,'on');
for m = 1:height(cfg.mcs)
    plot(ax, data.SNR_dB, values(:,m), marks{m}, 'Color',colors(m,:), ...
        'LineWidth',1.8, 'MarkerSize',11-2*m, ...
        'DisplayName',char(cfg.mcs.Name(m)));
end
yline(ax,cfg.blerLimit,':','Color',colors(4,:),'LineWidth',1.6, ...
    'DisplayName',sprintf('Порог %.2f',cfg.blerLimit));
grid(ax,'on');
xlabel(ax,'E_s/N_0, дБ'); ylabel(ax,'BLER');
xticks(ax,data.SNR_dB.');
yticks(ax,unique([0 cfg.blerLimit 0.25 0.5 0.75 1]));
ylim(ax,[-0.04 1.04]);
xlim(ax,[min(data.SNR_dB)-0.3 max(data.SNR_dB)+0.3]);
title(ax,'Вероятность ошибки блока в канале A');
legend(ax,'Location','northoutside','Orientation','horizontal');
exportgraphics(ax, fullfile(cfg.figuresDir, 'bler.png'), 'Resolution', 180);
end

function plotComparison(cfg, data, colors)
f = figure('Name','Strategies','Visible','on','Position',[110 110 1070 460]);
layout = tiledlayout(f,1,2,'TileSpacing','compact');
values = [data.Goodput_Mbps, 100*data.Loss];
labels = [cellstr(cfg.mcs.Name); {'Адаптация'}];
titles = {'Успешная скорость, Мбит/с', 'Недоставленные блоки, %'};
for k = 1:2
    ax = nexttile(layout);
    v = values(:,k);
    b = bar(ax, v, 'FaceColor','flat');
    b.CData = colors;
    xticks(ax,1:numel(v)); xticklabels(ax,labels); xtickangle(ax,20);
    grid(ax,'on'); ylim(ax,[0 max(1,max(v)*1.18)]);
    title(ax,titles{k});
    for j = 1:numel(v)
        text(ax,j,v(j),sprintf('%.3f',v(j)), ...
            'HorizontalAlignment','center', 'VerticalAlignment','bottom');
    end
end
exportgraphics(layout, fullfile(cfg.figuresDir, 'strategies.png'), 'Resolution', 180);
end
