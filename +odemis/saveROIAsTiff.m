function saveROIAsTiff(ax, fig)
appData = guidata(fig);

if ~isfield(appData, 'roiPoints') || size(appData.roiPoints, 1) ~= 2
    uialert(fig, 'Please select an ROI first', 'No ROI Selected');
    return;
end

if ~isfield(appData.simulationData, 'spectralCube') || isempty(appData.simulationData.spectralCube)
    uialert(fig, 'No spectral cube available', 'Data Error');
    return;
end

point1 = appData.roiPoints(1, :);
point2 = appData.roiPoints(2, :);
rowStart = min(point1(1), point2(1));
rowEnd = max(point1(1), point2(1));
colStart = min(point1(2), point2(2));
colEnd = max(point1(2), point2(2));

cube = appData.simulationData.spectralCube;
rowStart = max(1, rowStart);
colStart = max(1, colStart);
rowEnd = min(size(cube, 1), rowEnd);
colEnd = min(size(cube, 2), colEnd);

minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
if ~isempty(minSlider) && ~isempty(maxSlider)
    wavelengthRange = [minSlider.Value, maxSlider.Value];
else
    wavelengthRange = [appData.simulationData.wavelengths(1), appData.simulationData.wavelengths(end)];
end

[filename, pathname] = uiputfile({'*.tif;*.tiff', 'TIFF Files (*.tif, *.tiff)'}, 'Save ROI as OME-TIFF');
if isequal(filename, 0) || isequal(pathname, 0)
    return;
end

[~, name, ext] = fileparts(filename);
if ~strcmpi(ext, '.tif') && ~strcmpi(ext, '.tiff')
    filename = [name '.tif'];
end

fullpath = fullfile(pathname, filename);

result = odemis.buildRoiResult(appData, rowStart, rowEnd, colStart, colEnd, wavelengthRange);

hWaitbar = waitbar(0, 'Writing OME-TIFF...', 'Name', 'Saving ROI');
try
    summary = odemis.writeOdemisTiff(fullpath, result);
    close(hWaitbar);

    message = sprintf('Saved %d pages to:\n%s', summary.numPages, fullpath);
    if ~isempty(summary.warnings)
        message = sprintf('%s\n\nWarnings:\n%s', message, strjoin(summary.warnings, newline));
    end
    msgbox(message, 'ROI Saved');

catch ME
    if exist('hWaitbar', 'var') && ishandle(hWaitbar)
        close(hWaitbar);
    end
    errordlg(sprintf('Error saving ROI TIFF: %s', ME.message), 'File Error');
end
end
