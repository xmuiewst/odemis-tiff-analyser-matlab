function [ax, btnGrid] = createAxisWithControls(parentGrid, row, col, tag, titleText, fig)
axisGrid = uigridlayout(parentGrid, [2, 1]);
axisGrid.Layout.Row = row;
axisGrid.Layout.Column = col;
axisGrid.RowHeight = {'1x', 'fit'};

ax = uiaxes(axisGrid, 'Tag', tag);
title(ax, titleText);

btnGrid = uigridlayout(axisGrid, [1, 6]);
btnGrid.Layout.Row = 2;
btnGrid.ColumnWidth = repmat({'fit'}, 1, 6);

if strcmp(tag, 'totalMappingAxes')
    importTiffBtn = uibutton(btnGrid, 'push', 'Text', 'ImportTIFF', ...
        'ButtonPushedFcn', @(btn, event) odemis.importTiffCallback(ax, fig));
    importTiffBtn.Layout.Column = 1;

    saveBtn = uibutton(btnGrid, 'push', 'Text', 'SaveData', ...
        'ButtonPushedFcn', @(btn, event) odemis.saveAxesData(ax, strrep(titleText, ' ', '_')));
    saveBtn.Layout.Column = 2;
end

if strcmp(tag, 'roiMappingAxes')
    originalBtn = uibutton(btnGrid, 'push', 'Text', 'Original', ...
        'ButtonPushedFcn', @(btn, event) odemis.showOriginalROIMapping(fig));
    originalBtn.Layout.Column = 1;

    fwhmBtn = uibutton(btnGrid, 'push', 'Text', 'FWHM', ...
        'ButtonPushedFcn', @(btn, event) odemis.calculateFWHM(fig));
    fwhmBtn.Layout.Column = 2;

    peakWlBtn = uibutton(btnGrid, 'push', 'Text', 'Peak WL', ...
        'ButtonPushedFcn', @(btn, event) odemis.calculatePeakWavelength(fig));
    peakWlBtn.Layout.Column = 3;

    peakIntensityBtn = uibutton(btnGrid, 'push', 'Text', 'Peak Intensity', ...
        'ButtonPushedFcn', @(btn, event) odemis.calculatePeakIntensity(fig));
    peakIntensityBtn.Layout.Column = 4;

    saveDataBtn = uibutton(btnGrid, 'push', 'Text', 'SaveData', ...
        'ButtonPushedFcn', @(btn, event) odemis.saveAxesData(ax, strrep(titleText, ' ', '_')));
    saveDataBtn.Layout.Column = 5;

    saveTifDataBtn = uibutton(btnGrid, 'push', 'Text', 'SaveTIFData', ...
        'ButtonPushedFcn', @(btn, event) odemis.saveROIAsTiff(ax, fig));
    saveTifDataBtn.Layout.Column = 6;
end

if strcmp(tag, 'totalSpectrumAxes') || strcmp(tag, 'roiSpectrumAxes')
    saveExcelBtn = uibutton(btnGrid, 'push', 'Text', 'SaveExcel', ...
        'ButtonPushedFcn', @(btn, event) odemis.saveSpectrumToExcel(ax, fig, titleText));
    saveExcelBtn.Layout.Column = 1;
end
end
