function selectPixel(src, ~, mode)
fig = ancestor(src, 'figure');
appData = guidata(fig);

if isfield(appData, 'selectingROI') && appData.selectingROI
    return;
end

if isfield(appData.simulationData, 'spectralRows') && isfield(appData.simulationData, 'spectralCols')
    spectralRows = appData.simulationData.spectralRows;
    spectralCols = appData.simulationData.spectralCols;
else
    spectralRows = size(appData.simulationData.totalSpectra, 1);
    spectralCols = size(appData.simulationData.totalSpectra, 2);
end

ax = src.Parent;
point = ax.CurrentPoint(1, 1:2);

xLim = ax.XLim;
yLim = ax.YLim;

j = round((point(1) - xLim(1)) / (xLim(2) - xLim(1)) * spectralCols);
i = round((point(2) - yLim(1)) / (yLim(2) - yLim(1)) * spectralRows);
i = max(1, min(i, spectralRows));
j = max(1, min(j, spectralCols));

if strcmp(mode, 'total')
    appData.selectedPixelTotal = [i, j];
end

guidata(fig, appData);

odemis.updateTotalDisplaysOnly(fig);
end
