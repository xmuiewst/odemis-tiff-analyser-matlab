function selectROICallback(fig)
appData = guidata(fig);
uialert(fig, 'Please click two points on the MAPPING image to define the ROI', ...
    'Select ROI', 'Icon', 'info');

appData.selectingROI = true;
appData.roiPoints = [];
guidata(fig, appData);

ax1Children = findobj(appData.ax1, 'Type', 'image');
if ~isempty(ax1Children)
    set(ax1Children, 'ButtonDownFcn', @(src, event) odemis.selectROIPoint(src, event, fig));
end
end
