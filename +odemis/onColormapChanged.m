function onColormapChanged(fig, which, key)
appData = guidata(fig);

if strcmp(which, 'total')
    appData.totalColormap = key;
else
    appData.roiColormap = key;
end
guidata(fig, appData);

if isempty(appData.simulationData) || ~isfield(appData.simulationData, 'spectralCube')
    return;
end

if strcmp(which, 'total')
    if ~isfield(appData, 'currentTotalMapType') || isempty(appData.currentTotalMapType)
        return;
    end
else
    if ~isfield(appData, 'roiPoints') || size(appData.roiPoints, 1) ~= 2
        return;
    end
end

odemis.applyMappingMode(fig, which, guidata(fig));
end
