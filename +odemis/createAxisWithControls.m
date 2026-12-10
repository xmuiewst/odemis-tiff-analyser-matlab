function [ax, btnGrid] = createAxisWithControls(parentGrid, row, col, tag, titleText, fig)
isMapAxis = strcmp(tag, 'totalMappingAxes') || strcmp(tag, 'roiMappingAxes');
isSpectrumAxis = strcmp(tag, 'totalSpectrumAxes') || strcmp(tag, 'roiSpectrumAxes');

if isMapAxis
    numRows = 3;
    which = 'roi';
    if strcmp(tag, 'totalMappingAxes')
        which = 'total';
    end
else
    numRows = 1;
    which = 'spectrum';
end
numCols = 4;

axisGrid = uigridlayout(parentGrid, [2, 1]);
axisGrid.Layout.Row = row;
axisGrid.Layout.Column = col;
axisGrid.RowHeight = {'1x', 'fit'};

ax = uiaxes(axisGrid, 'Tag', tag);
title(ax, titleText);

btnGrid = uigridlayout(axisGrid, [numRows, numCols]);
btnGrid.Layout.Row = 2;
btnGrid.RowHeight = repmat({'fit'}, 1, numRows);
btnGrid.ColumnWidth = repmat({'1x'}, 1, numCols);
btnGrid.Padding = [0, 2, 0, 0];

if isMapAxis
    modes = odemis.mappingModes();
    for k = 1:size(modes, 1)
        buttonRow = 1 + floor((k - 1) / numCols);
        buttonCol = 1 + mod(k - 1, numCols);
        btn = uibutton(btnGrid, 'push', ...
            'Text', modes{k, 2}, ...
            'Tag', sprintf('%sMapBtn_%s', which, modes{k, 1}), ...
            'FontSize', 9, ...
            'ButtonPushedFcn', @(src, event) odemis.onMappingButtonPushed(fig, which, modes{k, 1}));
        btn.Layout.Row = buttonRow;
        btn.Layout.Column = buttonCol;
    end

    [fwhmNames, fwhmKeys] = odemis.fwhmMethods();
    fwhmDropdown = uidropdown(btnGrid, ...
        'Items', fwhmNames, ...
        'ItemsData', fwhmKeys, ...
        'Value', 'fwhm', ...
        'Tag', sprintf('%sFwhmDropdown', which), ...
        'FontSize', 9, ...
        'ValueChangedFcn', @(src, event) odemis.onMappingButtonPushed(fig, which, src.Value));
    fwhmDropdown.Layout.Row = 2;
    fwhmDropdown.Layout.Column = 4;

    [cmapNames, cmapKeys] = odemis.availableColormaps();
    cmapDropdown = uidropdown(btnGrid, ...
        'Items', cmapNames, ...
        'ItemsData', cmapKeys, ...
        'Value', 'parula', ...
        'Tag', sprintf('%sColormapDropdown', which), ...
        'FontSize', 9, ...
        'ValueChangedFcn', @(src, event) odemis.onColormapChanged(fig, which, src.Value));
    cmapDropdown.Layout.Row = 3;
    cmapDropdown.Layout.Column = 1;

    [exportLabels, exportKeys] = odemis.exportOptions(which);
    exportDropdown = uidropdown(btnGrid, ...
        'Items', exportLabels, ...
        'ItemsData', exportKeys, ...
        'Value', exportKeys{1}, ...
        'Tag', sprintf('%sExportDropdown', which), ...
        'FontSize', 9, ...
        'ValueChangedFcn', @(src, event) odemis.onExportSelected(fig, ax, which, src.Value, titleText));

    if strcmp(which, 'total')
        importBtn = uibutton(btnGrid, 'push', 'Text', 'ImportTIFF', 'FontSize', 9, ...
            'Tag', 'importTiffButton', ...
            'ButtonPushedFcn', @(btn, event) odemis.importTiffCallback(ax, fig));
        importBtn.Layout.Row = 3;
        importBtn.Layout.Column = 2;

        exportDropdown.Layout.Row = 3;
        exportDropdown.Layout.Column = [3 4];
    else
        exportDropdown.Layout.Row = 3;
        exportDropdown.Layout.Column = [2 4];
    end
end

if isSpectrumAxis
    [exportLabels, exportKeys] = odemis.exportOptions('spectrum');
    exportDropdown = uidropdown(btnGrid, ...
        'Items', exportLabels, ...
        'ItemsData', exportKeys, ...
        'Value', exportKeys{1}, ...
        'Tag', sprintf('spectrumExportDropdown_%s', tag), ...
        'FontSize', 9, ...
        'ValueChangedFcn', @(src, event) odemis.onExportSelected(fig, ax, 'spectrum', src.Value, titleText));
    exportDropdown.Layout.Row = 1;
    exportDropdown.Layout.Column = [1 2];
end
end
