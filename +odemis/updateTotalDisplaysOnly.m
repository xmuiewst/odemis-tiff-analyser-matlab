function updateTotalDisplaysOnly(fig)
appData = guidata(fig);
if isempty(appData) || ~isfield(appData, 'simulationData') || isempty(appData.simulationData)
    return;
end

odemis.updatePointSpectrum(fig, appData);
odemis.drawMainOverlays(fig, appData);
end
