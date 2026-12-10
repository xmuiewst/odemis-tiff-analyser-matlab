function selectROICallback(fig)
appData = guidata(fig);

if isempty(appData) || ~isfield(appData, 'simulationData') || isempty(appData.simulationData)
    uialert(fig, 'Import a TIFF file first', 'No Data');
    return;
end

switched = false;
if ~odemis.mainAxesUsesSpectralGrid(appData)
    appData.totalView = 'mapping';
    guidata(fig, appData);
    odemis.renderTotalMap(fig, guidata(fig));
    odemis.drawMainOverlays(fig, guidata(fig));
    appData = guidata(fig);
    switched = true;
end

message = 'Please click two points on the MAPPING image to define the ROI';
if switched
    message = ['The main panel was showing a SEM/preview layer, whose pixel grid differs from ' ...
        'the spectral grid. Switched it back to the mapping view so the ROI is well defined. ' ...
        'Now click two corners on the main map.'];
end
uialert(fig, message, 'Select ROI', 'Icon', 'info');

appData.selectingROI = true;
appData.roiPoints = [];
guidata(fig, appData);

ax1Children = findobj(appData.ax1, 'Type', 'image');
if ~isempty(ax1Children)
    set(ax1Children, 'ButtonDownFcn', @(src, event) odemis.selectROIPoint(src, event, fig));
end
end
