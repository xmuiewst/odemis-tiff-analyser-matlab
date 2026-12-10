function drawMainOverlays(fig, appData)
if nargin < 2 || isempty(appData)
    appData = guidata(fig);
end

ax1 = appData.ax1;
delete(findobj(ax1, 'Tag', 'selectedPixelMarker'));
delete(findobj(ax1, 'Tag', 'roiBoxMarker'));

img = findobj(ax1, 'Type', 'image');
if isempty(img)
    return;
end

if ~odemis.mainAxesUsesSpectralGrid(appData)
    return;
end

i_total = appData.selectedPixelTotal(1);
j_total = appData.selectedPixelTotal(2);

hold(ax1, 'on');
rect = rectangle(ax1, 'Position', [j_total - 0.5, i_total - 0.5, 1, 1], ...
    'EdgeColor', 'r', 'LineWidth', 1.5);
rect.Tag = 'selectedPixelMarker';

if isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2
    p1 = appData.roiPoints(1, :);
    p2 = appData.roiPoints(2, :);
    r0 = min(p1(1), p2(1));
    r1 = max(p1(1), p2(1));
    c0 = min(p1(2), p2(2));
    c1 = max(p1(2), p2(2));
    roiRect = rectangle(ax1, 'Position', [c0 - 0.5, r0 - 0.5, c1 - c0 + 1, r1 - r0 + 1], ...
        'EdgeColor', 'y', 'LineWidth', 1.5, 'LineStyle', '--');
    roiRect.Tag = 'roiBoxMarker';
end
hold(ax1, 'off');
end
