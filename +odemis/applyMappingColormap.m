function applyMappingColormap(ax, mode, dataRange)
if nargin < 3
    dataRange = [];
end

visibleMin = 380;
visibleMax = 780;
mapRange = dataRange;
if isempty(mapRange) || numel(mapRange) ~= 2 || any(~isfinite(mapRange)) || mapRange(1) >= mapRange(2)
    mapRange = [];
end

switch mode
    case 'peak_wl'
        colormap(ax, odemis.createVisibleLightColormap());
        odemis.safeClim(ax, [visibleMin, visibleMax]);
    case 'peak_wl_nm'
        colormap(ax, odemis.createVisibleLightColormap());
        odemis.safeClim(ax, [visibleMin, visibleMax]);
    case 'peak_wl_jet'
        colormap(ax, jet(256));
        odemis.safeClim(ax, mapRange);
    case 'peak_wl_turbo'
        colormap(ax, turbo(256));
        odemis.safeClim(ax, mapRange);
    case 'peak_wl_hsv'
        colormap(ax, hsv(256));
        odemis.safeClim(ax, mapRange);
    case 'fit_rsquare'
        colormap(ax, parula(256));
        odemis.safeClim(ax, [0, 1]);
    case 'centroid'
        colormap(ax, turbo(256));
        odemis.safeClim(ax, mapRange);
    otherwise
        colormap(ax, parula(256));
        odemis.safeClim(ax, mapRange);
end
end
