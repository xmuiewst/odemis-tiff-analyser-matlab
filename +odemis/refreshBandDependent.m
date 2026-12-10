function refreshBandDependent(fig, live)
if nargin < 2 || isempty(live)
    live = false;
end

persistent lastRefresh
if live
    if isempty(lastRefresh)
        lastRefresh = tic;
    elseif toc(lastRefresh) < 0.09
        return;
    end
    lastRefresh = tic;
end

appData = guidata(fig);

if isempty(appData) || ~isfield(appData, 'simulationData') || isempty(appData.simulationData)
    return;
end

minSlider = odemis.fieldOrDefault(appData, 'minWavelengthSlider', []);
maxSlider = odemis.fieldOrDefault(appData, 'maxWavelengthSlider', []);

if isempty(minSlider) || ~isvalid(minSlider) || isempty(maxSlider) || ~isvalid(maxSlider)
    minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
    maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
end

if ~isempty(minSlider) && ~isempty(maxSlider) && minSlider.Value > maxSlider.Value
    maxSlider.Value = minSlider.Value;
end

okTotal = true;
if odemis.liveBandUpdateAffordable(appData, 'total')
    okTotal = odemis.updateBandMappingFast(fig, 'total', appData, live);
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
    okRoi = true;
    if odemis.liveBandUpdateAffordable(appData, 'roi')
        okRoi = odemis.updateBandMappingFast(fig, 'roi', appData, live);
    end
    if ~okRoi
        roiMode = odemis.fieldOrDefault(appData, 'roiMappingMode', 'intensity');
        if odemis.isBandDependentMode(roiMode)
            odemis.renderRoiMap(fig, guidata(fig));
        end
    end
end

if ~live
    odemis.drawMainOverlays(fig, guidata(fig));
end

if live
    drawnow limitrate;
else
    drawnow;
end
end
