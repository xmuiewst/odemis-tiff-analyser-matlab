function appData = renderRoiMap(fig, appData)
if nargin < 2 || isempty(appData)
    appData = guidata(fig);
end

ax3 = findobj(fig, 'Tag', 'roiMappingAxes');
if isempty(ax3)
    return;
end

hasRoi = isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2;

if ~hasRoi
    cla(ax3);
    title(ax3, 'ROI Mapping');
    axis(ax3, 'image');
    colorbar(ax3, 'off');
    return;
end

appData = odemis.applyMappingMode(fig, 'roi', appData);
end
