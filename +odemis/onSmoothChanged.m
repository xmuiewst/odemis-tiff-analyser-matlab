function onSmoothChanged(fig, window)
appData = guidata(fig);
appData.roiSmoothWindow = window;
guidata(fig, appData);

if isempty(appData.simulationData) || ~isfield(appData.simulationData, 'spectralCube')
    return;
end

appData = guidata(fig);

viewMode = odemis.fieldOrDefault(appData, 'totalView', 'mapping');
if strcmp(viewMode, 'mapping')
    odemis.renderTotalMap(fig, appData);
end

if isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2
    odemis.renderRoiMap(fig, appData);
    odemis.updateROISpectrum(fig, appData.roiPoints(1,1), appData.roiPoints(2,1), ...
        appData.roiPoints(1,2), appData.roiPoints(2,2));
end

odemis.updatePointSpectrum(fig, guidata(fig));

if ~isempty(window) && window > 1
    odemis.showTransientStatus(fig, sprintf( ...
        'Smoothing: %.0f pt applied to displayed spectra and to FWHM/R2 fits', window));
else
    odemis.showTransientStatus(fig, 'Smoothing: off');
end
end
