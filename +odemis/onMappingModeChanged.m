function onMappingModeChanged(fig, mode)
appData = guidata(fig);
appData.mappingMode = mode;
guidata(fig, appData);

if isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2
    odemis.applyMappingMode(fig, mode, appData);
end
end
