function onSmoothChanged(fig, window)
appData = guidata(fig);
appData.roiSmoothWindow = window;
guidata(fig, appData);

if isfield(appData, 'mappingMode') && ~isempty(appData.mappingMode)
    odemis.onMappingModeChanged(fig, appData.mappingMode);
end
end
