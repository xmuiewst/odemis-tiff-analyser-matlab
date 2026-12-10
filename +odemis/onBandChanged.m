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
if isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2
    mode = 'intensity';
    if isfield(appData, 'mappingMode') && ~isempty(appData.mappingMode)
        mode = appData.mappingMode;
    end
    if strcmp(mode, 'intensity') || strcmp(mode, 'band_ratio')
        odemis.applyMappingMode(fig, mode, guidata(fig));
    end
end
end
