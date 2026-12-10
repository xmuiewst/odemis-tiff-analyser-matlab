function lineScanClick(src, event, fig)
appData = guidata(fig);
if ~isfield(appData, 'selectingLineScan') || ~appData.selectingLineScan
    return;
end

ax = src.Parent;
isRoiAx = strcmp(ax.Tag, 'roiMappingAxes');

point = event.IntersectionPoint(1:2);
localRow = round(point(2));
localCol = round(point(1));

if isRoiAx
    b = odemis.roiBounds(appData);
    roiRows = b.rowEnd - b.rowStart + 1;
    roiCols = b.colEnd - b.colStart + 1;
    localRow = max(1, min(roiRows, localRow));
    localCol = max(1, min(roiCols, localCol));
    fullRow = b.rowStart + localRow - 1;
    fullCol = b.colStart + localCol - 1;
else
    rows = size(appData.simulationData.spectralCube, 1);
    cols = size(appData.simulationData.spectralCube, 2);
    localRow = max(1, min(rows, localRow));
    localCol = max(1, min(cols, localCol));
    fullRow = localRow;
    fullCol = localCol;
end

if isfield(appData, 'linePreview') && all(isvalid(appData.linePreview))
    delete(appData.linePreview);
end

appData.lineScanPoints = [appData.lineScanPoints; fullRow, fullCol];
appData.lineScanDisplayPoints = [appData.lineScanDisplayPoints; localRow, localCol];
guidata(fig, appData);

if size(appData.lineScanPoints, 1) == 1
    hold(ax, 'on');
    appData.linePreview = plot(ax, localCol, localRow, 'o', 'MarkerSize', 10, ...
        'MarkerEdgeColor', 'w', 'MarkerFaceColor', 'r', 'LineWidth', 2);
    hold(ax, 'off');
    guidata(fig, appData);
    return;
end

p1 = appData.lineScanDisplayPoints(1, :);
p2 = appData.lineScanDisplayPoints(2, :);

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

full1 = appData.lineScanPoints(1, :);
full2 = appData.lineScanPoints(2, :);

img = findobj(ax, 'Type', 'image');
if ~isempty(img)
    if isRoiAx
        set(img, 'ButtonDownFcn', @(s, e) odemis.selectPixelROI(s, e, fig));
    else
        set(img, 'ButtonDownFcn', @(s, e) odemis.selectPixel(s, e, 'total'));
    end
end

odemis.runLineScan(fig, full1, full2);
end
