function tf = liveBandUpdateAffordable(appData, which)
tf = false;

if isempty(appData) || ~isfield(appData, 'simulationData') || isempty(appData.simulationData)
    return;
end

data = odemis.activeData(appData);
if ~isfield(data, 'spectralCube') || isempty(data.spectralCube)
    return;
end

maxPixels = 30000;

if strcmp(which, 'total')
    numPixels = size(data.spectralCube, 1) * size(data.spectralCube, 2);
else
    if ~isfield(appData, 'roiPoints') || size(appData.roiPoints, 1) ~= 2
        return;
    end
    p1 = appData.roiPoints(1, :);
    p2 = appData.roiPoints(2, :);
    numPixels = (abs(p1(1) - p2(1)) + 1) * (abs(p1(2) - p2(2)) + 1);
end

tf = numPixels <= maxPixels;
end
