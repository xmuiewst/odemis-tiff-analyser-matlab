function selectROIPoint(src, event, fig)
appData = guidata(fig);
if ~appData.selectingROI
    return;
end

point = event.IntersectionPoint(1:2);
row = round(point(2));
col = round(point(1));

if isfield(appData, 'tempRect') && isvalid(appData.tempRect)
    delete(appData.tempRect);
end

appData.roiPoints = [appData.roiPoints; row, col];
guidata(fig, appData);

if size(appData.roiPoints, 1) == 1
    appData.tempRect = rectangle(appData.ax1, 'Position', [col - 0.5, row - 0.5, 1, 1], ...
        'EdgeColor', 'k', 'LineWidth', 2, 'LineStyle', '--');
elseif size(appData.roiPoints, 1) == 2
    point1 = appData.roiPoints(1, :);
    point2 = appData.roiPoints(2, :);

    rowStart = min(point1(1), point2(1));
    rowEnd = max(point1(1), point2(1));
    colStart = min(point1(2), point2(2));
    colEnd = max(point1(2), point2(2));

    width = colEnd - colStart + 1;
    height = rowEnd - rowStart + 1;

    appData.tempRect = rectangle(appData.ax1, ...
        'Position', [colStart - 0.5, rowStart - 0.5, width, height], ...
        'EdgeColor', 'k', 'LineWidth', 2, 'LineStyle', '--');

    odemis.processROI(fig);
    appData.selectingROI = false;

    set(appData.tempRect, 'LineStyle', '-');

    guidata(fig, appData);

    ax1Children = findobj(appData.ax1, 'Type', 'image');
    if ~isempty(ax1Children)
        set(ax1Children, 'ButtonDownFcn', @(src, event) odemis.selectPixel(src, event, 'total'));
    end
end

guidata(fig, appData);
end
