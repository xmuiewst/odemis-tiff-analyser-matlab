function startLineScan(fig)
appData = guidata(fig);
if isempty(appData.simulationData) || ~isfield(appData.simulationData, 'spectralCube')
    uialert(fig, 'Import a TIFF file first', 'No Data');
    return;
end

if ~odemis.mainAxesUsesSpectralGrid(appData)
    appData.totalView = 'mapping';
    guidata(fig, appData);
    odemis.renderTotalMap(fig, guidata(fig));
    odemis.drawMainOverlays(fig, guidata(fig));
    appData = guidata(fig);
end

hasRoi = isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2;
if hasRoi
    uialert(fig, ['Click two points on EITHER the main map or the ROI map. ' ...
        'Clicks on the ROI map are mapped back to full-image coordinates.'], ...
        'Line Scan', 'Icon', 'info');
else
    uialert(fig, 'Click two points on the main map to define the line scan.', ...
        'Line Scan', 'Icon', 'info');
end

appData.lineScanPoints = [];
appData.lineScanDisplayPoints = [];
appData.selectingLineScan = true;
appData.selectingROI = false;
guidata(fig, appData);

ax1 = appData.ax1;
img1 = findobj(ax1, 'Type', 'image');
if isempty(img1)
    uialert(fig, 'Import a TIFF file first', 'No Data');
    return;
end
set(img1, 'ButtonDownFcn', @(src, event) odemis.lineScanClick(src, event, fig));

if hasRoi
    ax3 = appData.ax3;
    img3 = findobj(ax3, 'Type', 'image');
    if ~isempty(img3)
        set(img3, 'ButtonDownFcn', @(src, event) odemis.lineScanClick(src, event, fig));
    end
end
end
