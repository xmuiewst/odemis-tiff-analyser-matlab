function onMappingButtonPushed(fig, which, mode)
appData = guidata(fig);

if isempty(appData.simulationData) || ~isfield(appData.simulationData, 'spectralCube')
    uialert(fig, 'Import a TIFF file first', 'No Data');
    return;
end

if strcmp(which, 'total')
    appData.totalMappingMode = mode;
    appData.displayMode = 'clband';
else
    if ~isfield(appData, 'roiPoints') || size(appData.roiPoints, 1) ~= 2
        uialert(fig, 'Select an ROI first (Select ROI button, then two clicks on the main map).', ...
            'No ROI Selected');
        return;
    end
    appData.roiMappingMode = mode;
end

guidata(fig, appData);

if strcmp(which, 'total')
    odemis.updateDisplays(fig);
    dropdown = findobj(fig, 'Tag', 'displayModeDropdown');
    if ~isempty(dropdown)
        dropdown.Value = 'clband';
    end
end

odemis.applyMappingMode(fig, which, guidata(fig));
end
