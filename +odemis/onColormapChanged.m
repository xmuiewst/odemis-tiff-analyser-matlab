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
    viewMode = odemis.fieldOrDefault(appData, 'totalView', 'mapping');
    if strcmp(viewMode, 'raw')
        odemis.renderTotalMap(fig, guidata(fig));
        odemis.drawMainOverlays(fig, guidata(fig));
        return;
    end
    if ~isfield(appData, 'currentTotalMapType') || isempty(appData.currentTotalMapType)
        return;
    end
    odemis.renderTotalMap(fig, guidata(fig));
    return;
end

if ~isfield(appData, 'roiPoints') || size(appData.roiPoints, 1) ~= 2
    return;
end
odemis.renderRoiMap(fig, guidata(fig));
end
