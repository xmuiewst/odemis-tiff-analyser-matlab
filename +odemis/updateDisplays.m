function updateDisplays(fig)
appData = guidata(fig);
if isempty(appData) || ~isfield(appData, 'simulationData') || isempty(appData.simulationData)
    return;
end

data = appData.simulationData;

if isfield(data, 'spectralRows') && isfield(data, 'spectralCols')
    spectralRows = data.spectralRows;
    spectralCols = data.spectralCols;
else
    spectralRows = size(data.totalSpectra, 1);
    spectralCols = size(data.totalSpectra, 2);
end

appData.selectedPixelTotal(1) = min(max(1, appData.selectedPixelTotal(1)), spectralRows);
appData.selectedPixelTotal(2) = min(max(1, appData.selectedPixelTotal(2)), spectralCols);

if ~isfield(appData, 'totalView') || isempty(appData.totalView)
    appData.totalView = 'mapping';
end

guidata(fig, appData);

appData = odemis.renderTotalMap(fig, appData);
odemis.updatePointSpectrum(fig, appData);

if isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2
    appData = odemis.renderRoiMap(fig, appData);
    odemis.updateROISpectrum(fig, appData.roiPoints(1,1), appData.roiPoints(2,1), ...
        appData.roiPoints(1,2), appData.roiPoints(2,2));
else
    cla(appData.ax3);
    title(appData.ax3, 'ROI Mapping');
    axis(appData.ax3, 'image');
    colorbar(appData.ax3, 'off');
    cla(appData.ax4);
    title(appData.ax4, 'ROI Spectrum');
    appData.ax4.UserData = [];
    guidata(fig, appData);
end

drawnow;
end
