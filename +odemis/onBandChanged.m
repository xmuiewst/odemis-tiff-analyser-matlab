function onBandChanged(fig)
appData = guidata(fig);
minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
if isempty(minSlider) || isempty(maxSlider)
    return;
end

if minSlider.Value > maxSlider.Value
    maxSlider.Value = minSlider.Value;
end

odemis.updateDisplays(fig);

if isempty(appData.simulationData) || ~isfield(appData.simulationData, 'spectralCube')
    return;
end

bandDependent = {'intensity', 'band_ratio'};

totalMode = odemis.fieldOrDefault(appData, 'totalMappingMode', 'intensity');
if any(strcmp(totalMode, bandDependent))
    odemis.applyMappingMode(fig, 'total', guidata(fig));
end

if isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2
    roiMode = odemis.fieldOrDefault(appData, 'roiMappingMode', 'intensity');
    if any(strcmp(roiMode, bandDependent))
        odemis.applyMappingMode(fig, 'roi', guidata(fig));
    end
end
end
