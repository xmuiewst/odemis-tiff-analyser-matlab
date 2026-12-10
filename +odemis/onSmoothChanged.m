function onSmoothChanged(fig, window)
appData = guidata(fig);
appData.roiSmoothWindow = window;
guidata(fig, appData);

if isempty(appData.simulationData) || ~isfield(appData.simulationData, 'spectralCube')
    return;
end

viewMode = odemis.fieldOrDefault(appData, 'totalView', 'mapping');
if strcmp(viewMode, 'mapping')
    odemis.renderTotalMap(fig, guidata(fig));
end

if isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2
    odemis.renderRoiMap(fig, guidata(fig));
end
end
