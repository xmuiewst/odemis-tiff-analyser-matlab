function drawMainOverlays(fig, appData)
if nargin < 2 || isempty(appData)
    appData = guidata(fig);
end

ax1 = appData.ax1;

img = findobj(ax1, 'Type', 'image');
if isempty(img) || ~isvalid(img(1))
    return;
end

pixelRect = findobj(ax1, 'Tag', 'selectedPixelMarker');
roiRect = findobj(ax1, 'Tag', 'roiBoxMarker');
pixelRect = pixelRect(isvalid(pixelRect));
roiRect = roiRect(isvalid(roiRect));

if ~odemis.mainAxesUsesSpectralGrid(appData)
    if ~isempty(pixelRect), delete(pixelRect); end
    if ~isempty(roiRect), delete(roiRect); end
    return;
end

i_total = appData.selectedPixelTotal(1);
j_total = appData.selectedPixelTotal(2);
pixelPos = [j_total - 0.5, i_total - 0.5, 1, 1];

if isempty(pixelRect)
    pixelRect = rectangle(ax1, 'Position', pixelPos, ...
        'EdgeColor', 'r', 'LineWidth', 1.5, 'Tag', 'selectedPixelMarker');
else
    pixelRect(1).Position = pixelPos;
end

hasRoi = isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2;

if ~hasRoi
    if ~isempty(roiRect), delete(roiRect); end
    return;
end

p1 = appData.roiPoints(1, :);
p2 = appData.roiPoints(2, :);
r0 = min(p1(1), p2(1));
r1 = max(p1(1), p2(1));
c0 = min(p1(2), p2(2));
c1 = max(p1(2), p2(2));
roiPos = [c0 - 0.5, r0 - 0.5, c1 - c0 + 1, r1 - r0 + 1];

if isempty(roiRect)
    roiRect = rectangle(ax1, 'Position', roiPos, ...
        'EdgeColor', 'y', 'LineWidth', 1.5, 'LineStyle', '--', 'Tag', 'roiBoxMarker');
else
    roiRect(1).Position = roiPos;
end
end
