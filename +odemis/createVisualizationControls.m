function createVisualizationControls(panel, fig)
gridLayout = uigridlayout(panel, [1, 3]);
gridLayout.RowHeight = repmat({'fit'}, 1, 20);
gridLayout.ColumnWidth = {'fit', 'fit', '1x'};
gridLayout.Padding = [10, 10, 10, 10];

displayModeLabel = uilabel(gridLayout, 'Text', 'Display Mode:', 'FontSize', 10);
displayModeLabel.Layout.Row = 1;
displayModeLabel.Layout.Column = 1;

[displayModeItems, displayModeData] = odemis.displayModes();
displayModeDropdown = uidropdown(gridLayout, ...
    'Items', displayModeItems, ...
    'ItemsData', displayModeData, ...
    'Value', 'secondary', ...
    'Tag', 'displayModeDropdown', ...
    'ValueChangedFcn', @(src, event) odemis.onDisplayModeChanged(fig, src.Value));
displayModeDropdown.Layout.Row = 1;
displayModeDropdown.Layout.Column = [2 3];

mappingLabel = uilabel(gridLayout, 'Text', 'Mapping:', 'FontSize', 10);
mappingLabel.Layout.Row = 4;
mappingLabel.Layout.Column = 1;

modes = odemis.mappingModes();
mappingDropdown = uidropdown(gridLayout, ...
    'Items', modes(:, 2)', ...
    'ItemsData', modes(:, 1)', ...
    'Value', 'intensity', ...
    'Tag', 'mappingModeDropdown', ...
    'ValueChangedFcn', @(src, event) odemis.onMappingModeChanged(fig, src.Value));
mappingDropdown.Layout.Row = 4;
mappingDropdown.Layout.Column = [2 3];

smoothLabel = uilabel(gridLayout, 'Text', 'Smoothing:', 'FontSize', 10);
smoothLabel.Layout.Row = 5;
smoothLabel.Layout.Column = 1;

smoothPopup = uidropdown(gridLayout, ...
    'Items', {'None', '5 pt', '9 pt', '15 pt', '25 pt'}, ...
    'ItemsData', [1, 5, 9, 15, 25], ...
    'Value', 1, ...
    'Tag', 'roiSmoothPopup', ...
    'ValueChangedFcn', @(src, event) odemis.onSmoothChanged(fig, src.Value));
smoothPopup.Layout.Row = 5;
smoothPopup.Layout.Column = [2 3];

minLabel = uilabel(gridLayout, 'Text', 'Min WL (nm):', 'FontSize', 10);
minLabel.Layout.Row = 14;
minLabel.Layout.Column = 1;
minSlider = uislider(gridLayout, 'Limits', [200 800], 'Value', 200, ...
    'Tag', 'minWavelengthSlider', ...
    'ValueChangedFcn', @(src, event) odemis.onBandChanged(fig));
minSlider.Layout.Row = 14;
minSlider.Layout.Column = 2;

maxLabel = uilabel(gridLayout, 'Text', 'Max WL (nm):', 'FontSize', 10);
maxLabel.Layout.Row = 15;
maxLabel.Layout.Column = 1;
maxSlider = uislider(gridLayout, 'Limits', [200 800], 'Value', 800, ...
    'Tag', 'maxWavelengthSlider', ...
    'ValueChangedFcn', @(src, event) odemis.onBandChanged(fig));
maxSlider.Layout.Row = 15;
maxSlider.Layout.Column = 2;

selectROIBtn = uibutton(gridLayout, 'push', 'Text', 'Select ROI', ...
    'ButtonPushedFcn', @(btn, event) odemis.selectROICallback(fig));
selectROIBtn.Layout.Row = 16;
selectROIBtn.Layout.Column = [1 2];

lineScanBtn = uibutton(gridLayout, 'push', 'Text', 'Line Scan', ...
    'Tag', 'lineScanButton', ...
    'ButtonPushedFcn', @(btn, event) odemis.startLineScan(fig));
lineScanBtn.Layout.Row = 17;
lineScanBtn.Layout.Column = [1 2];

avgSpectrumBtn = uibutton(gridLayout, 'push', 'Text', 'ROI Avg Spectrum', ...
    'Tag', 'roiAvgButton', ...
    'ButtonPushedFcn', @(btn, event) odemis.showRoiAverageSpectrum(fig));
avgSpectrumBtn.Layout.Row = 18;
avgSpectrumBtn.Layout.Column = [1 2];

exportReportBtn = uibutton(gridLayout, 'push', 'Text', 'Export Report', ...
    'Tag', 'exportReportButton', ...
    'ButtonPushedFcn', @(btn, event) odemis.exportAnalysisReport(fig));
exportReportBtn.Layout.Row = 19;
exportReportBtn.Layout.Column = [1 2];
end
