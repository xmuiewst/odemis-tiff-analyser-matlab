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

appData = guidata(fig);

okTotal = false;
if odemis.liveBandUpdateAffordable(appData, 'total')
    okTotal = odemis.updateBandMappingFast(fig, 'total', appData);
else
    okTotal = true;
end
if ~okTotal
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
end

if isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2
    okRoi = false;
    if odemis.liveBandUpdateAffordable(appData, 'roi')
        okRoi = odemis.updateBandMappingFast(fig, 'roi', guidata(fig));
    else
        okRoi = true;
    end
    if ~okRoi
        roiMode = odemis.fieldOrDefault(appData, 'roiMappingMode', 'intensity');
        if odemis.isBandDependentMode(roiMode)
            odemis.renderRoiMap(fig, guidata(fig));
        end
    end
end

odemis.drawMainOverlays(fig, guidata(fig));
drawnow limitrate;
end