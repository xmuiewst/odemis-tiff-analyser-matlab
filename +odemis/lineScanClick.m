function lineScanClick(src, event, fig)
appData = guidata(fig);
if ~isfield(appData, 'selectingLineScan') || ~appData.selectingLineScan
    return;
end

point = event.IntersectionPoint(1:2);
row = round(point(2));
col = round(point(1));

ax = src.Parent;
rows = size(appData.simulationData.spectralCube, 1);
cols = size(appData.simulationData.spectralCube, 2);
row = max(1, min(rows, row));
col = max(1, min(cols, col));

if isfield(appData, 'linePreview') && all(isvalid(appData.linePreview))
    delete(appData.linePreview);
end

appData.lineScanPoints = [appData.lineScanPoints; row, col];
guidata(fig, appData);

if size(appData.lineScanPoints, 1) == 1
    hold(ax, 'on');
    appData.linePreview = plot(ax, col, row, 'o', 'MarkerSize', 10, ...
        'MarkerEdgeColor', 'w', 'MarkerFaceColor', 'r', 'LineWidth', 2);
    hold(ax, 'off');
    guidata(fig, appData);
    return;
end

p1 = appData.lineScanPoints(1, :);
p2 = appData.lineScanPoints(2, :);

hold(ax, 'on');
appData.linePreview = [ ...
    plot(ax, [p1(2), p2(2)], [p1(1), p2(1)], 'r-', 'LineWidth', 2), ...
    plot(ax, p1(2), p1(1), 'o', 'MarkerSize', 10, 'MarkerEdgeColor', 'w', ...
        'MarkerFaceColor', 'r', 'LineWidth', 2), ...
    plot(ax, p2(2), p2(1), 's', 'MarkerSize', 10, 'MarkerEdgeColor', 'w', ...
        'MarkerFaceColor', 'b', 'LineWidth', 2)];
hold(ax, 'off');

appData.selectingLineScan = false;
guidata(fig, appData);

odemis.runLineScan(fig, p1, p2);
end
