function refreshBandDependent(fig)
appData = guidata(fig);

if isempty(appData) || ~isfield(appData, 'simulationData') || isempty(appData.simulationData)
    return;
end

minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
if ~isempty(minSlider) && ~isempty(maxSlider) && minSlider.Value > maxSlider.Value
    maxSlider.Value = minSlider.Value;
end

viewMode = odemis.fieldOrDefault(appData, 'totalView', 'mapping');

if strcmp(viewMode, 'raw')
    layer = odemis.fieldOrDefault(appData, 'displayMode', 'clband');
    if strcmp(layer, 'clband')
        odemis.renderTotalMap(fig, guidata(fig));
    end
else
    totalMode = odemis.fieldOrDefault(appData, 'totalMappingMode', 'intensity');
    if odemis.isBandDependentMode(totalMode)
        odemis.renderTotalMap(fig, guidata(fig));
    end
end

if isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2
    roiMode = odemis.fieldOrDefault(appData, 'roiMappingMode', 'intensity');
    if odemis.isBandDependentMode(roiMode)
        odemis.renderRoiMap(fig, guidata(fig));
    end
end

odemis.drawMainOverlays(fig, guidata(fig));
end
