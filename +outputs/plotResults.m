function plotResults(cfg, results)
% Единые цвета режимов на всех рисунках. Настройки MATLAB не изменяются.
if ~isfolder(cfg.figuresDir)
    mkdir(cfg.figuresDir);
end
colors = [0.00 0.46 0.41; 0.15 0.35 0.73; 0.78 0.30 0.09; 0.10 0.19 0.30];
plotBER(cfg, results.ber, colors);
plotMCS(cfg, results.selection, colors, 'bler');
plotMCS(cfg, results.selection, colors, 'goodput');
plotStrategies(cfg, results.summary, colors);
end

function plotBER(cfg, data, colors)
f = figure('Name','QPSK BER','Color','w','Position',[40 60 900 485]);
ax = axes('Parent',f);
db = linspace(min(data.EbN0_dB),max(data.EbN0_dB),201);
semilogy(ax, db, phy.qpskBER(db), 'Color',colors(2,:), ...
    'LineWidth',1.8,'DisplayName','Теория QPSK');
hold(ax,'on');
ok = data.Errors > 0;
if any(ok)
    p = data.BER(ok);
    errorbar(ax, data.EbN0_dB(ok), p, max(0,p-data.Lower95(ok)), ...
        max(0,data.Upper95(ok)-p), 'o', 'Color',colors(3,:), ...
        'MarkerSize',7, 'MarkerFaceColor','w', 'LineStyle','none', ...
        'LineWidth',1.5,'DisplayName','OFDM, 95%-й интервал Уилсона');
end
% Для точки без ошибок ноль не определён на логарифмической оси.
if any(~ok)
    semilogy(ax,data.EbN0_dB(~ok),data.Upper95(~ok),'v', ...
        'Color',colors(3,:),'MarkerSize',8,'LineWidth',1.5, ...
        'DisplayName','Верхняя граница при 0 ошибках');
end
xticks(ax,data.EbN0_dB.');
xlim(ax,[min(db)-0.25 max(db)+0.25]);
xlabel(ax,'E_b/N_0, дБ'); ylabel(ax,'BER');
title(ax,'QPSK в канале A');
legend(ax,'Location','southwest','Color','w','TextColor','k');
styleAxes(ax);
exportPlot(ax, cfg, 'ber.png');
end

function plotMCS(cfg, data, colors, metric)
isBLER = strcmp(metric,'bler');
if isBLER
    values = [data.BLER1 data.BLER2 data.BLER3];
    heading = 'Вероятность ошибки блока в канале A';
else
    values = [data.G1_Mbps data.G2_Mbps data.G3_Mbps];
    heading = 'Успешная скорость и выбор MCS';
end
f = figure('Name',heading,'Color','w','Position',[80 80 980 490]);
ax = axes('Parent',f);
hold(ax,'on');
x = data.SNR_dB;
marks = {'-o','--s','-.^'};
for m = 1:height(cfg.mcs)
    plot(ax,x,values(:,m),marks{m},'Color',colors(m,:),'LineWidth',1.8, ...
        'MarkerSize',11-2*m,'DisplayName',char(cfg.mcs.Name(m)));
end
if isBLER
    yline(ax,cfg.blerLimit,':','Color',colors(4,:),'LineWidth',1.6, ...
        'DisplayName',sprintf('Порог %.2f',cfg.blerLimit));
    yticks(ax,unique([0 cfg.blerLimit 0.25 0.5 0.75 1]));
    ylim(ax,[-0.04 1.04]); ylabel(ax,'BLER');
else
    % Выбираем по G только среди режимов, прошедших ограничение BLER.
    used = data.Choice > 0;
    plot(ax,x(used),data.SelectedG_Mbps(used),'p','LineStyle','none', ...
        'Color',colors(4,:),'MarkerFaceColor',colors(4,:), ...
        'MarkerSize',13,'DisplayName','Выбор MCS');
    if any(~used)
        plot(ax,x(~used),zeros(nnz(~used),1),'kx','LineWidth',2, ...
            'MarkerSize',10,'DisplayName','Пропуск');
    end
    ylim(ax,[-1.8 1.12*max(cfg.mcs.Rate_Mbps)]);
    ylabel(ax,'G, Мбит/с');
end
xlabel(ax,'E_s/N_0, дБ');
xticks(ax,x.'); xlim(ax,[min(x)-0.45 max(x)+0.45]);
title(ax,heading);
legend(ax,'Location','northoutside','Orientation','horizontal', ...
    'Color','w','TextColor','k');
styleAxes(ax);
exportPlot(ax, cfg, [metric '.png']);
end

function plotStrategies(cfg, data, colors)
f = figure('Name','Сравнение стратегий','Color','w','Position',[110 110 1070 460]);
layout = tiledlayout(f,1,2,'TileSpacing','compact');
values = [data.Goodput_Mbps, 100*data.Loss];
labels = [cellstr(cfg.mcs.Name); {'Адаптация'}];
titles = {'Успешная скорость, Мбит/с', 'Недоставленные блоки, %'};
for k = 1:2
    ax = nexttile(layout);
    v = values(:,k);
    b = bar(ax,v,'FaceColor','flat');
    b.CData = colors;
    xticks(ax,1:numel(v)); xticklabels(ax,labels); xtickangle(ax,20);
    ylim(ax,[0 max(1,max(v)*1.18)]);
    title(ax,titles{k});
    styleAxes(ax);
    for j = 1:numel(v)
        text(ax,j,v(j),sprintf('%.3f',v(j)), 'Color','k', ...
            'HorizontalAlignment','center', 'VerticalAlignment','bottom');
    end
end
exportPlot(layout, cfg, 'strategies.png');
end

function styleAxes(ax)
grid(ax,'on');
set(ax,'Color','w','XColor','k','YColor','k','FontSize',11);
ax.Title.Color = 'k';
ax.XLabel.Color = 'k';
ax.YLabel.Color = 'k';
if ~isempty(ax.Toolbar)
    ax.Toolbar.Visible = 'off';
end
end

function exportPlot(target, cfg, file)
drawnow
exportgraphics(target,fullfile(cfg.figuresDir,file),'Resolution',300,'BackgroundColor','white');
end
