function createVisualizationControls(panel, fig)
gridLayout = uigridlayout(panel, [1, 3]);
gridLayout.RowHeight = repmat({'fit'}, 1, 16);
gridLayout.ColumnWidth = {'fit', 'fit', '1x'};
gridLayout.Padding = [10, 10, 10, 10];

displayModeLabel = uilabel(gridLayout, 'Text', 'Display Mode:', 'FontSize', 10);
displayModeLabel.Layout.Row = 1;
displayModeLabel.Layout.Column = 1;

displayModeDropdown = uidropdown(gridLayout, ...
    'Items', {'Secondary Electrons'}, ...
    'Value', 'Secondary Electrons', ...
    'Tag', 'displayModeDropdown', ...
    'ValueChangedFcn', @(src, event) odemis.updateDisplays(fig));
displayModeDropdown.Layout.Row = 1;
displayModeDropdown.Layout.Column = [2 3];

minLabel = uilabel(gridLayout, 'Text', 'Min WL (nm):', 'FontSize', 10);
minLabel.Layout.Row = 14;
minLabel.Layout.Column = 1;
minSlider = uislider(gridLayout, 'Limits', [200 800], 'Value', 200, ...
    'Tag', 'minWavelengthSlider', ...
    'ValueChangedFcn', @(src, event) odemis.updateDisplays(fig));
minSlider.Layout.Row = 14;
minSlider.Layout.Column = 2;

maxLabel = uilabel(gridLayout, 'Text', 'Max WL (nm):', 'FontSize', 10);
maxLabel.Layout.Row = 15;
maxLabel.Layout.Column = 1;
maxSlider = uislider(gridLayout, 'Limits', [200 800], 'Value', 800, ...
    'Tag', 'maxWavelengthSlider', ...
    'ValueChangedFcn', @(src, event) odemis.updateDisplays(fig));
maxSlider.Layout.Row = 15;
maxSlider.Layout.Column = 2;

selectROIBtn = uibutton(gridLayout, 'push', 'Text', 'Select ROI', ...
    'ButtonPushedFcn', @(btn, event) odemis.selectROICallback(fig));
selectROIBtn.Layout.Row = 16;
selectROIBtn.Layout.Column = [1 2];
end
