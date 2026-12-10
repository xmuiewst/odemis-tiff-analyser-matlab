function createVisualizationControls(panel, fig)
gridLayout = uigridlayout(panel, [1, 3]);
gridLayout.RowHeight = repmat({'fit'}, 1, 16);
gridLayout.ColumnWidth = {'fit', 'fit', '1x'};
gridLayout.Padding = [10, 10, 10, 10];

displayModeLabel = uilabel(gridLayout, 'Text', 'Display Mode:', 'FontSize', 10);
displayModeLabel.Layout.Row = 1;
displayModeLabel.Layout.Column = 1;

[displayModeItems, displayModeData] = odemis.displayModes();
displayModeDropdown = uidropdown(gridLayout, ...
    'Items', displayModeItems, ...
    'ItemsData', displayModeData, ...
    'Value', 'clband', ...
    'Tag', 'displayModeDropdown', ...
    'ValueChangedFcn', @(src, event) odemis.onDisplayModeChanged(fig, src.Value));
displayModeDropdown.Layout.Row = 1;
displayModeDropdown.Layout.Column = [2 3];

smoothLabel = uilabel(gridLayout, 'Text', 'Smoothing:', 'FontSize', 10);
smoothLabel.Layout.Row = 2;
smoothLabel.Layout.Column = 1;

smoothPopup = uidropdown(gridLayout, ...
    'Items', {'None', '5 pt', '9 pt', '15 pt', '25 pt'}, ...
    'ItemsData', [1, 5, 9, 15, 25], ...
    'Value', 1, ...
    'Tag', 'roiSmoothPopup', ...
    'ValueChangedFcn', @(src, event) odemis.onSmoothChanged(fig, src.Value));
smoothPopup.Layout.Row = 2;
smoothPopup.Layout.Column = [2 3];

denoiseLabel = uilabel(gridLayout, 'Text', 'Denoise:', 'FontSize', 10);
denoiseLabel.Layout.Row = 3;
denoiseLabel.Layout.Column = 1;

denoisePopup = uidropdown(gridLayout, ...
    'Items', {'Off', 'Savitzky-Golay 11p', 'Savitzky-Golay 21p', 'PCA 4 comp', 'PCA 8 comp', 'PCA 16 comp'}, ...
    'ItemsData', {'off', 'sg11', 'sg21', 'pca4', 'pca8', 'pca16'}, ...
    'Value', 'off', ...
    'Tag', 'denoisePopup', ...
    'ValueChangedFcn', @(src, event) odemis.onDenoiseChanged(fig, src.Value));
denoisePopup.Layout.Row = 3;
denoisePopup.Layout.Column = [2 3];

minLabel = uilabel(gridLayout, 'Text', 'Min WL (nm):', 'FontSize', 10);
minLabel.Layout.Row = 8;
minLabel.Layout.Column = 1;
minSlider = uislider(gridLayout, 'Limits', [200 800], 'Value', 200, ...
    'Tag', 'minWavelengthSlider', ...
    'ValueChangingFcn', @(src, event) odemis.onBandChanging(fig, src, event), ...
    'ValueChangedFcn', @(src, event) odemis.onBandChanged(fig, src, event));
minSlider.Layout.Row = 8;
minSlider.Layout.Column = 2;

maxLabel = uilabel(gridLayout, 'Text', 'Max WL (nm):', 'FontSize', 10);
maxLabel.Layout.Row = 9;
maxLabel.Layout.Column = 1;
maxSlider = uislider(gridLayout, 'Limits', [200 800], 'Value', 800, ...
    'Tag', 'maxWavelengthSlider', ...
    'ValueChangingFcn', @(src, event) odemis.onBandChanging(fig, src, event), ...
    'ValueChangedFcn', @(src, event) odemis.onBandChanged(fig, src, event));
maxSlider.Layout.Row = 9;
maxSlider.Layout.Column = 2;

selectROIBtn = uibutton(gridLayout, 'push', 'Text', 'Select ROI', ...
    'ButtonPushedFcn', @(btn, event) odemis.selectROICallback(fig));
selectROIBtn.Layout.Row = 10;
selectROIBtn.Layout.Column = [1 2];

analysisLabel = uilabel(gridLayout, 'Text', 'Analysis:', 'FontSize', 10);
analysisLabel.Layout.Row = 12;
analysisLabel.Layout.Column = 1;

analysisPopup = uidropdown(gridLayout, ...
    'Items', {'Line scan', 'ROI average spectrum', 'Trend / fit panel'}, ...
    'ItemsData', {'linescan', 'roiaverage', 'trend'}, ...
    'Value', 'roiaverage', ...
    'Tag', 'analysisPopup');
analysisPopup.Layout.Row = 12;
analysisPopup.Layout.Column = 2;

analysisBtn = uibutton(gridLayout, 'push', 'Text', 'Open', 'FontSize', 10, ...
    'ButtonPushedFcn', @(btn, event) odemis.onAnalysisToolSelected(fig, analysisPopup.Value));
analysisBtn.Layout.Row = 12;
analysisBtn.Layout.Column = 3;

exportLabel = uilabel(gridLayout, 'Text', 'Export:', 'FontSize', 10);
exportLabel.Layout.Row = 13;
exportLabel.Layout.Column = 1;

exportPopup = uidropdown(gridLayout, ...
    'Items', {'Analysis report (xlsx)', 'Spectral cube (.mat/.h5)', 'Publication figure'}, ...
    'ItemsData', {'report', 'cube', 'pubfigure'}, ...
    'Value', 'report', ...
    'Tag', 'exportToolPopup');
exportPopup.Layout.Row = 13;
exportPopup.Layout.Column = 2;

exportBtn = uibutton(gridLayout, 'push', 'Text', 'Export', 'FontSize', 10, ...
    'ButtonPushedFcn', @(btn, event) odemis.onToolExportSelected(fig, exportPopup.Value));
exportBtn.Layout.Row = 13;
exportBtn.Layout.Column = 3;

appData = guidata(fig);
if isstruct(appData)
    appData.minWavelengthSlider = minSlider;
    appData.maxWavelengthSlider = maxSlider;
    guidata(fig, appData);
end
end