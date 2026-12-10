function stats = computeRoiStats(appData)
point1 = appData.roiPoints(1, :);
point2 = appData.roiPoints(2, :);

rowRange = sort([point1(1), point2(1)]);
colRange = sort([point1(2), point2(2)]);

options = struct();
if isfield(appData, 'roiSmoothWindow') && ~isempty(appData.roiSmoothWindow)
    options.smoothWindow = appData.roiSmoothWindow;
end

stats = odemis.roiAverageSpectrum(odemis.activeData(appData), rowRange, colRange, options);
end
