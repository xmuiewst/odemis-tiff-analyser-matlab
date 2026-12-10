function showTrendPanel(fig)
appData = guidata(fig);

if ~isfield(appData, 'trendPoints') || isempty(appData.trendPoints)
    appData.trendPoints = zeros(0, 4);
end
guidata(fig, appData);

panel = figure('Name', 'Trend and Dependence Fit', 'NumberTitle', 'off', ...
    'Color', 'white', 'Position', [180, 140, 820, 720]);

panelData = struct();
panelData.trendPoints = appData.trendPoints;
guidata(panel, panelData);

layout = uigridlayout(panel, [3, 2]);
layout.RowHeight = {'fit', '1x', 150};
layout.ColumnWidth = {'1x', 'fit'};
layout.Padding = [10, 10, 10, 10];

inputLayout = uigridlayout(layout, [1, 6]);
inputLayout.Layout.Row = 1;
inputLayout.Layout.Column = [1 2];
inputLayout.ColumnWidth = {'fit', 'fit', 'fit', 'fit', 'fit', 'fit'};

xLabel = uilabel(inputLayout, 'Text', 'Excitation (V or K):', 'FontSize', 10);
xLabel.Layout.Column = 1;
xEdit = uieditfield(inputLayout, 'numeric', 'Value', 5, 'Tag', 'trendXField');
xEdit.Layout.Column = 2;

addBtn = uibutton(inputLayout, 'push', 'Text', 'Add current ROI', ...
    'ButtonPushedFcn', @(btn, event) odemis.onAddTrendPoint(panel, fig));
addBtn.Layout.Column = 3;

fitPopup = uidropdown(inputLayout, ...
    'Items', {'Varshni (E vs T)', 'Arrhenius (I vs T)', 'Linear', 'Quadratic', 'Power law'}, ...
    'ItemsData', {'varshni', 'arrhenius', 'linear', 'quadratic', 'power'}, ...
    'Value', 'linear', 'Tag', 'trendFitPopup');
fitPopup.Layout.Column = 4;

fitBtn = uibutton(inputLayout, 'push', 'Text', 'Fit', ...
    'ButtonPushedFcn', @(btn, event) odemis.onRefreshTrendPlot(panel, fig));
fitBtn.Layout.Column = 5;

clearBtn = uibutton(inputLayout, 'push', 'Text', 'Clear', ...
    'ButtonPushedFcn', @(btn, event) odemis.onClearTrendPoints(panel, fig));
clearBtn.Layout.Column = 6;

ax = uiaxes(layout);
ax.Layout.Row = 2;
ax.Layout.Column = [1 2];
title(ax, 'Add ROI measurements, then fit');
grid(ax, 'on');
xlabel(ax, 'Excitation');
ylabel(ax, 'Value');

infoLayout = uigridlayout(layout, [1, 1]);
infoLayout.Layout.Row = 3;
infoLayout.Layout.Column = [1 2];
infoLayout.RowHeight = {'fit'};
infoArea = uitextarea(infoLayout, 'Editable', 'off', 'FontSize', 11, ...
    'Tag', 'trendInfoArea', ...
    'Value', {'No points yet.'});
infoArea.Layout.Row = 1;

panelData.trendPoints = appData.trendPoints;
guidata(panel, panelData);

odemis.onRefreshTrendPlot(panel, fig);
end
