function runLineScan(fig, p1, p2)
appData = guidata(fig);

minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
options = struct();
if ~isempty(minSlider) && ~isempty(maxSlider)
    options.band = sort([minSlider.Value, maxSlider.Value]);
end

profile = odemis.lineScanProfile(appData.simulationData, p1, p2, options);
appData.lineScanData = profile;
guidata(fig, appData);

odemis.showLineScanFigure(fig, profile);
end
