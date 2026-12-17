%% Digital LDO sweep figures: Figure I (sweeps) and Figure J (trade-off)
% Values are from the ADE Explorer sweep results.
% Baseline: 11 um switches, 10 MHz clock, 100 nF output capacitor.
% All runs start with the output capacitor at 0.9 V (ic = 900m on C0).
% Hollow markers = point not valid for that metric (see notes below).

clear; close all;

%% ---------------- Data ----------------
% Width sweep (fclk = 10 MHz, C = 100 nF)
W.x          = [6 8 11 16 22];                 % switch width (um)
W.droop      = [64.19 40.99 49.59 36.54 30.03]; % droop after 1 -> 10 mA step (mV)
W.rip10      = [0.2065 3.025 22.2 26.85 36.79];  % peak-to-peak ripple at 10 mA (mV)
W.droopValid = [false true true true true];     % 6 um: all 16 switches on, out of regulation
W.ripValid   = [false true true true true];
W.labels     = {'6 \mum (out of regulation)','8 \mum','','16 \mum','22 \mum'};
W.lblPos     = {'r','r','','l','a'};            % label side: r/l = right/left, a/b = above/below

% Clock sweep (W = 11 um, C = 100 nF)
F.x          = [2 5 10 20 50];                  % clock frequency (MHz)
F.droop      = [142.3 72.58 49.59 19.97 8.416];
F.rip10      = [17.44 16.19 22.2 11.41 7.042];
F.droopValid = [true true true true true];
F.ripValid   = [true true true true true];
F.labels     = {'2 MHz','5 MHz','','20 MHz','50 MHz'};
F.lblPos     = {'a','b','','b','b'};

% Capacitance sweep (W = 11 um, fclk = 10 MHz)
C.x          = [22 47 100 220 470];             % output capacitance (nF)
C.droop      = [174.3 94.35 49.59 25.2 11.08];
C.rip10      = [16.0 17.0 22.2 14.28 7.193];
C.droopValid = [true true true true true];
C.ripValid   = [true true true true true];
C.labels     = {'22 nF','47 nF','','220 nF','470 nF'};
C.lblPos     = {'r','a','','l','a'};

base = [49.59 22.2];                            % baseline droop and 10 mA ripple (mV)

cDroop = [0.80 0.20 0.20];
cRip   = [0.10 0.35 0.70];

%% ---------------- Figure I: three sweep panels ----------------
fig1 = figure('Color','w','Units','centimeters','Position',[2 2 26 10]);
tl = tiledlayout(1,3,'TileSpacing','compact','Padding','compact');

% (a) Width
nexttile;
plotSeries(W.x, W.droop, W.droopValid, cDroop, 'o', 'Droop');
plotSeries(W.x, W.rip10, W.ripValid,   cRip,   's', 'Ripple at 10 mA');
xline(11,'--k','Baseline','LabelVerticalAlignment','top','HandleVisibility','off');
xticks(W.x); xlim([4 24]);
xlabel('Switch width (\mum)'); ylabel('Voltage (mV)');
title('(a) Switch width'); grid on; box on;
lgd = legend('NumColumns',2);
try
    lgd.Layout.Tile = 'south';      % below all three panels (R2020b and newer)
catch
    lgd.Location = 'northeast';     % older MATLAB: empty top-right corner of panel (a)
end

% (b) Clock
nexttile;
plotSeries(F.x, F.droop, F.droopValid, cDroop, 'o', 'Droop');
plotSeries(F.x, F.rip10, F.ripValid,   cRip,   's', 'Ripple at 10 mA');
set(gca,'XScale','log');
xline(10,'--k','Baseline','LabelVerticalAlignment','top','HandleVisibility','off');
xticks(F.x); xlim([1.5 70]);
xlabel('Clock frequency (MHz)'); ylabel('Voltage (mV)');
title('(b) Clock frequency'); grid on; box on;

% (c) Capacitance
nexttile;
plotSeries(C.x, C.droop, C.droopValid, cDroop, 'o', 'Droop');
plotSeries(C.x, C.rip10, C.ripValid,   cRip,   's', 'Ripple at 10 mA');
set(gca,'XScale','log');
xline(100,'--k','Baseline','LabelVerticalAlignment','top','HandleVisibility','off');
xticks(C.x); xlim([15 650]);
xlabel('Output capacitance (nF)'); ylabel('Voltage (mV)');
title('(c) Output capacitance'); grid on; box on;

saveFigure(fig1, 'fig_I_sweeps.png');

%% ---------------- Figure J: droop against ripple ----------------
fig2 = figure('Color','w','Units','centimeters','Position',[2 2 17 15]);
hold on;
cW = [0.85 0.33 0.10];
cF = [0.00 0.45 0.74];
cC = [0.47 0.67 0.19];

tradeSeries(W, cW, 'o', 'Width sweep');
tradeSeries(F, cF, 's', 'Clock sweep');
tradeSeries(C, cC, '^', 'Capacitance sweep');

plot(base(1), base(2), 'p', 'MarkerSize', 16, 'MarkerFaceColor', 'k', ...
     'MarkerEdgeColor', 'k', 'DisplayName', 'Baseline (11 \mum, 10 MHz, 100 nF)');

set(gca,'XScale','log','YScale','log');
xlabel('Droop after 1 \rightarrow 10 mA step (mV)');
ylabel('Peak-to-peak ripple at 10 mA (mV)');
title('Speed-ripple trade-off');
grid on; box on;
legend('Location','southoutside','NumColumns',2);
xlim([7 250]); ylim([0.15 60]);

saveFigure(fig2, 'fig_J_tradeoff.png');

%% ---------------- Local functions ----------------
function plotSeries(x, y, valid, col, mk, name)
% Line through valid points, filled markers for valid, hollow for invalid.
    plot(x(valid), y(valid), ['-' mk], 'Color', col, 'LineWidth', 1.5, ...
         'MarkerFaceColor', col, 'MarkerSize', 7, 'DisplayName', name);
    hold on;
    if any(~valid)
        plot(x(~valid), y(~valid), mk, 'Color', col, 'LineWidth', 1.2, ...
             'MarkerFaceColor', 'w', 'MarkerSize', 7, 'HandleVisibility', 'off');
    end
end

function tradeSeries(S, col, mk, name)
% One sweep on the trade-off plot. A point is valid only if both metrics are.
    valid = S.droopValid & S.ripValid;
    plot(S.droop(valid), S.rip10(valid), ['-' mk], 'Color', col, 'LineWidth', 1.3, ...
         'MarkerFaceColor', col, 'MarkerSize', 8, 'DisplayName', name);
    if any(~valid)
        plot(S.droop(~valid), S.rip10(~valid), mk, 'Color', col, 'LineWidth', 1.2, ...
             'MarkerFaceColor', 'w', 'MarkerSize', 8, 'HandleVisibility', 'off');
    end
    for k = 1:numel(S.x)
        if isempty(S.labels{k}), continue; end
        x = S.droop(k); y = S.rip10(k);
        switch S.lblPos{k}
            case 'r', tx = x*1.08; ty = y;      ha = 'left';   va = 'middle';
            case 'l', tx = x/1.08; ty = y;      ha = 'right';  va = 'middle';
            case 'a', tx = x;      ty = y*1.2;  ha = 'center'; va = 'bottom';
            case 'b', tx = x;      ty = y/1.15; ha = 'center'; va = 'top';
        end
        text(tx, ty, S.labels{k}, 'Color', col, 'FontSize', 9, ...
             'HorizontalAlignment', ha, 'VerticalAlignment', va);
    end
end

function saveFigure(fig, fname)
% 300 dpi PNG in the current folder.
    try
        exportgraphics(fig, fname, 'Resolution', 300);
    catch
        print(fig, fname, '-dpng', '-r300');
    end
    fprintf('Saved %s\n', fname);
end
