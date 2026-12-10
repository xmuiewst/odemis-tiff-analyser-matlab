function startLineScan(fig)
appData = guidata(fig);
if isempty(appData.simulationData) || ~isfield(appData.simulationData, 'spectralCube')
    uialert(fig, 'Import a TIFF file first', 'No Data');
    return;
end

uialert(fig, ['Click two points on the MAPPING image to define the line scan. ' ...
    'The first click sets the start, the second the end.'], 'Line Scan', 'Icon', 'info');

appData.lineScanPoints = [];
appData.selectingLineScan = true;
appData.selectingROI = false;
guidata(fig, appData);

ax1 = appData.ax1;
img = findobj(ax1, 'Type', 'image');
if isempty(img)
    uialert(fig, 'Import a TIFF file first', 'No Data');
    return;
end
set(img, 'ButtonDownFcn', @(src, event) odemis.lineScanClick(src, event, fig));
end
