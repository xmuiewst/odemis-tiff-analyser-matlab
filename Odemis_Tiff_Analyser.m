function Odemis_Tiff_Analyser()
screenSize = get(groot, 'ScreenSize');
screenWidth = screenSize(3);
screenHeight = screenSize(4);
figWidth = screenWidth * 0.8;
figHeight = screenHeight * 0.8;
figX = (screenWidth - figWidth) / 2;
figY = (screenHeight - figHeight) / 2;

fig = uifigure('Name', 'Odemis Tiff Analyser', ...
    'Position', [figX, figY, figWidth, figHeight], ...
    'Resize', 'on', 'Color', 'white');

mainGrid = uigridlayout(fig, [4, 3]);
mainGrid.RowHeight = {'fit', '1x', 'fit', 25};
mainGrid.ColumnWidth = {0, '1x', 'fit'};

titleLabel = uilabel(mainGrid, 'Text', 'Odemis Tiff Analyser', 'FontSize', 20);
titleLabel.Layout.Row = 1;
titleLabel.Layout.Column = [1 3];
titleLabel.HorizontalAlignment = 'center';

visPanel = uipanel(mainGrid, 'Title', 'Visualization Options', 'FontSize', 12);
visPanel.Layout.Row = 2;
visPanel.Layout.Column = 3;
odemis.createVisualizationControls(visPanel, fig);

centerGrid = uigridlayout(mainGrid, [2, 2]);
centerGrid.Layout.Row = 2;
centerGrid.Layout.Column = 2;
centerGrid.RowHeight = {'1x', '1x'};
centerGrid.ColumnWidth = {'1x', '1x'};
centerGrid.Padding = [10 10 10 10];

[ax1, ~] = odemis.createAxisWithControls(centerGrid, 1, 1, 'totalMappingAxes', 'Total/Import Intensity Mapping', fig);
[ax2, ~] = odemis.createAxisWithControls(centerGrid, 1, 2, 'totalSpectrumAxes', 'Total/Import Spectrum', fig);
[ax3, ~] = odemis.createAxisWithControls(centerGrid, 2, 1, 'roiMappingAxes', 'ROI Mapping', fig);
[ax4, ~] = odemis.createAxisWithControls(centerGrid, 2, 2, 'roiSpectrumAxes', 'ROI Spectrum', fig);

odemis.enableSpectrumClickFit(fig, ax2);
odemis.enableSpectrumClickFit(fig, ax4);

bottomGrid = uigridlayout(mainGrid, [1, 1]);
bottomGrid.Layout.Row = 3;
bottomGrid.Layout.Column = [1 3];

statusLabel = uilabel(bottomGrid, ...
    'Text', 'Ready. Import an ODEMIS TIFF to begin.', ...
    'Tag', 'statusLabel', ...
    'FontSize', 11, ...
    'HorizontalAlignment', 'left');
statusLabel.Layout.Row = 1;
statusLabel.Layout.Column = 1;

copyrightGrid = uigridlayout(mainGrid, [1, 1]);
copyrightGrid.Layout.Row = 4;
copyrightGrid.Layout.Column = [1 3];
copyrightGrid.Padding = [0, 0, 0, 5];

copyrightLabel = uilabel(copyrightGrid, ...
    'Text', 'Designed by Sentong Wang, Xiamen University, 2025.09', ...
    'FontSize', 10, 'FontAngle', 'italic', 'HorizontalAlignment', 'center');
copyrightLabel.Layout.Row = 1;
copyrightLabel.Layout.Column = 1;

appData = struct();
appData.ax1 = ax1;
appData.ax2 = ax2;
appData.ax3 = ax3;
appData.ax4 = ax4;
appData.selectedPixelTotal = [1, 1];
appData.roiPoints = [];
appData.selectingROI = false;
appData.simulationData = [];
appData.currentROIMapType = 'intensity';
appData.originalROIMap = [];
appData.totalMappingMode = 'intensity';
appData.roiMappingMode = 'intensity';
appData.totalView = 'mapping';
appData.fitMode = struct('total', false, 'roi', false);
appData.totalColormap = 'parula';
appData.roiColormap = 'parula';
appData.statusText = 'Ready. Import an ODEMIS TIFF to begin.';
appData.minWavelengthSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
appData.maxWavelengthSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
guidata(fig, appData);
end
