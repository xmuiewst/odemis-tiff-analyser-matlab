function onBandChanged(fig, src, event)
appData = guidata(fig);

if isempty(appData) || ~isfield(appData, 'simulationData') || isempty(appData.simulationData)
    return;
end

appData.liveBand = [];
guidata(fig, appData);

minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');

if ~isempty(minSlider) && ~isempty(maxSlider) && minSlider.Value > maxSlider.Value
    maxSlider.Value = minSlider.Value;
end

odemis.refreshBandDependent(fig, false);
end
