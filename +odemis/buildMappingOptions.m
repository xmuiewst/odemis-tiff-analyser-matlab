function options = buildMappingOptions(fig, appData, data)
options = struct();
options.band = odemis.currentBand(fig, data);

if isfield(appData, 'roiSmoothWindow') && ~isempty(appData.roiSmoothWindow)
    options.smoothWindow = appData.roiSmoothWindow;
end

if isfield(appData, 'ratioBands') && ~isempty(appData.ratioBands)
    options.ratioBands = appData.ratioBands;
elseif numel(options.band) == 2
    mid = (options.band(1) + options.band(2)) / 2;
    options.ratioBands = [options.band(1), mid; mid, options.band(2)];
end
end
