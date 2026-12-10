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

cube = appData.simulationData.spectralCube;

rowStart = max(1, min(point1(1), point2(1)));
rowEnd = min(size(cube, 1), max(point1(1), point2(1)));
colStart = max(1, min(point1(2), point2(2)));
colEnd = min(size(cube, 2), max(point1(2), point2(2)));

if rowEnd < rowStart || colEnd < colStart
    uialert(fig, 'The ROI lies outside the image.', 'Invalid ROI');
    return;
end

[~, name] = fileparts(appData.simulationData.fullpath);
if isempty(name)
    name = 'roi';
end

[filename, pathname] = uiputfile({'*.tif;*.tiff', 'TIFF Files (*.tif, *.tiff)'}, ...
    'Save cropped ROI cube as TIFF', sprintf('%s_roi_%dx%d.tif', name, ...
    rowEnd - rowStart + 1, colEnd - colStart + 1));
if isequal(filename, 0) || isequal(pathname, 0)
    return;
end

[~, baseName, ext] = fileparts(filename);
if ~strcmpi(ext, '.tif') && ~strcmpi(ext, '.tiff')
    filename = [baseName '.tif'];
end

fullpath = fullfile(pathname, filename);

roiCube = cube(rowStart:rowEnd, colStart:colEnd, :);
wavelengths = appData.simulationData.wavelengths;

pixelSizeUm = [];
if isfield(appData.simulationData, 'meta') && ...
        isfield(appData.simulationData.meta, 'physicalSizeX') && ...
        ~isempty(appData.simulationData.meta.physicalSizeX)
    sizes = appData.simulationData.meta.physicalSizeX;
    finiteSizes = sizes(isfinite(sizes) & sizes > 0);
    if ~isempty(finiteSizes)
        pixelSizeUm = finiteSizes(end);
    end
end

hWaitbar = waitbar(0, 'Writing cropped cube...', 'Name', 'Saving ROI');
try
    summary = odemis.writeCroppedTiff(fullpath, roiCube, wavelengths, pixelSizeUm);
    close(hWaitbar);

    message = sprintf(['Saved %d x %d pixels, %d wavelength bands\n' ...
        '(%.1f - %.1f nm)\n\n%s'], ...
        rowEnd - rowStart + 1, colEnd - colStart + 1, summary.numPages, ...
        min(wavelengths), max(wavelengths), fullpath);

    if ~isempty(summary.warnings)
        message = sprintf('%s\n\nWarnings:\n%s', message, ...
            strjoin(summary.warnings, newline));
    end

    msgbox(message, 'ROI Cropped Cube Saved');
catch ME
    if exist('hWaitbar', 'var') && ishandle(hWaitbar)
        close(hWaitbar);
    end
    uialert(fig, sprintf('Save error: %s', ME.message), 'Error', 'Icon', 'error');
end
end
