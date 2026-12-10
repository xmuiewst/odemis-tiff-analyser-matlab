function data = activeData(appData)
data = appData.simulationData;
if isfield(appData, 'denoisedData') && ~isempty(appData.denoisedData) && ...
        isfield(appData.denoisedData, 'spectralCube')
    data = appData.denoisedData;
end
end
