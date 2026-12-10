function onRefreshTrendPlot(panel, mainFig)
panelAppData = guidata(panel);
points = panelAppData.trendPoints;

ax = findobj(panel, 'Type', 'axes');
ax = ax(1);
cla(ax);
grid(ax, 'on');

infoArea = findobj(panel, 'Tag', 'trendInfoArea');
fitPopup = findobj(panel, 'Tag', 'trendFitPopup');
fitType = fitPopup.Value;

if isempty(points) || size(points, 1) < 1
    title(ax, 'Add ROI measurements, then fit');
    if ~isempty(infoArea)
        infoArea.Value = {'No points yet. Select an ROI, set the excitation value, then click "Add current ROI".'};
    end
    return;
end

x = points(:, 1);
peakNm = points(:, 2);
fwhmNm = points(:, 3);
peakEv = points(:, 4);
if size(points, 2) >= 5
    peakIntensity = points(:, 5);
else
    peakIntensity = peakNm;
end

hold(ax, 'on');
plot(ax, x, peakEv, 'o', 'MarkerSize', 7, 'MarkerFaceColor', [0.2, 0.4, 0.8], ...
    'MarkerEdgeColor', 'k');
hold(ax, 'off');

lines = {};
lines{end + 1} = sprintf('Points: %d', size(points, 1));
lines{end + 1} = '';

switch fitType
    case 'varshni'
        fit = odemis.fitVarshni(x, peakEv);
        if fit.valid
            hold(ax, 'on');
            xFit = linspace(min(x), max(x), 200)';
            yFit = fit.e0 - fit.alpha * xFit .^ 2 ./ (xFit + fit.beta);
            plot(ax, xFit, yFit, '-', 'LineWidth', 2, 'Color', [0.85, 0.3, 0.2]);
            hold(ax, 'off');
            lines{end + 1} = 'Varshni: E(T) = E0 - alpha*T^2/(T+beta)';
            lines{end + 1} = sprintf('  E0 = %.4f eV', fit.e0);
            lines{end + 1} = sprintf('  alpha = %.4g eV/K', fit.alpha);
            lines{end + 1} = sprintf('  beta = %.1f K', fit.beta);
            lines{end + 1} = sprintf('  R^2 = %.5f', fit.rsquare);
            xlabel(ax, 'Temperature (K)');
            ylabel(ax, 'Peak energy (eV)');
        else
            lines{end + 1} = 'Varshni fit failed (need >= 4 points with temperature in K).';
        end

    case 'arrhenius'
        fit = odemis.fitArrhenius(x, peakIntensity);
        if fit.valid
            hold(ax, 'on');
            xFit = linspace(min(x), max(x), 200)';
            kB = 8.617333262e-5;
            yFit = fit.i0 ./ (1 + fit.c * exp(-fit.activationEnergy_eV ./ (kB * xFit)));
            plot(ax, xFit, yFit, '-', 'LineWidth', 2, 'Color', [0.85, 0.3, 0.2]);
            hold(ax, 'off');
            lines{end + 1} = 'Arrhenius: I(T) = I0 / (1 + C*exp(-Ea/kT))';
            lines{end + 1} = sprintf('  I0 = %.4g', fit.i0);
            lines{end + 1} = sprintf('  C = %.4g', fit.c);
            lines{end + 1} = sprintf('  Ea = %.4f eV', fit.activationEnergy_eV);
            lines{end + 1} = sprintf('  R^2 = %.5f', fit.rsquare);
            xlabel(ax, 'Temperature (K)');
            ylabel(ax, 'Peak intensity (counts)');
        else
            lines{end + 1} = 'Arrhenius fit failed (need >= 4 points with T > 0).';
        end

    otherwise
        fit = odemis.fitTrend(x, peakEv, fitType);
        if fit.valid
            hold(ax, 'on');
            plot(ax, fit.x, fit.fitted, '-', 'LineWidth', 2, 'Color', [0.85, 0.3, 0.2]);
            hold(ax, 'off');
            lines{end + 1} = sprintf('Fit: %s', fit.equation);
            lines{end + 1} = sprintf('R^2 = %.5f', fit.rsquare);
            xlabel(ax, 'Excitation (V or K)');
            ylabel(ax, 'Peak energy (eV)');
        else
            lines{end + 1} = 'Fit failed (not enough valid points).';
        end
end

lines{end + 1} = '';
lines{end + 1} = 'Measurements:';
lines{end + 1} = '  excitation | peak nm | FWHM nm | peak eV | intensity';
for k = 1:size(points, 1)
    lines{end + 1} = sprintf('  %8.4g | %8.2f | %8.2f | %8.5f | %.0f', ...
        points(k, 1), points(k, 2), points(k, 3), points(k, 4), ...
        peakIntensity(k));
end

if ~isempty(infoArea)
    infoArea.Value = lines;
end

title(ax, sprintf('Trend fit (%d points)', size(points, 1)));
end