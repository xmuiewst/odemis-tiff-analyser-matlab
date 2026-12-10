function onSmoothChanged(fig, window)
appData = guidata(fig);
appData.roiSmoothWindow = window;
guidata(fig, appData);

if isempty(appData.simulationData) || ~isfield(appData.simulationData, 'spectralCube')
    return;
end

if isfield(appData, 'currentTotalMapType') && ~isempty(appData.currentTotalMapType)
    odemis.applyMappingMode(fig, 'total', guidata(fig));
end
if isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2
    odemis.applyMappingMode(fig, 'roi', guidata(fig));
end
end
