function onDisplayModeChanged(fig, layer)
appData = guidata(fig);

if isempty(appData.simulationData) || ~isfield(appData.simulationData, 'spectralCube')
    return;
end

appData.displayMode = layer;
appData.totalView = 'raw';
guidata(fig, appData);

odemis.renderTotalMap(fig, guidata(fig));
odemis.drawMainOverlays(fig, guidata(fig));
end
