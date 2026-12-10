function onBandChanging(fig)
appData = guidata(fig);

if isempty(appData) || ~isfield(appData, 'simulationData') || isempty(appData.simulationData)
    return;
end

if ~odemis.liveBandUpdateAffordable(appData, 'total') && ...
        ~odemis.liveBandUpdateAffordable(appData, 'roi')
    return;
end

odemis.refreshBandDependent(fig);
end
