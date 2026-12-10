function saveOdemisTiff(ax, fig)
appData = guidata(fig);

if ~isfield(appData.simulationData, 'spectralCube') || isempty(appData.simulationData.spectralCube)
    uialert(fig, 'No spectral cube available', 'Data Error');
    return;
end

data = odemis.activeData(appData);
cubeRows = size(data.spectralCube, 1);
cubeCols = size(data.spectralCube, 2);

hasRoi = isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2;

if hasRoi
    b = odemis.clampedRoiBounds(appData, cubeRows, cubeCols);
    if ~b.valid
        uialert(fig, 'The ROI lies outside the image.', 'Invalid ROI');
        return;
    end
    rowStart = b.rowStart;
    rowEnd = b.rowEnd;
    colStart = b.colStart;
    colEnd = b.colEnd;
    scopeWord = 'ROI';
else
    rowStart = 1;
    rowEnd = cubeRows;
    colStart = 1;
    colEnd = cubeCols;
    scopeWord = 'full frame';
end

minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
if ~isempty(minSlider) && ~isempty(maxSlider)
    wavelengthRange = sort([minSlider.Value, maxSlider.Value]);
else
    wavelengthRange = [min(data.wavelengths), max(data.wavelengths)];
end

[~, name] = fileparts(data.fullpath);
if isempty(name)
    name = 'export';
end

[filename, pathname] = uiputfile({'*.tif;*.tiff', 'TIFF Files (*.tif, *.tiff)'}, ...
    sprintf('Save %s as ODEMIS-compatible OME-TIFF', scopeWord), ...
    sprintf('%s_%s_odemis.tif', name, regexprep(scopeWord, '\s+', '_')));

if isequal(filename, 0) || isequal(pathname, 0)
    return;
end

[~, baseName, ext] = fileparts(filename);
if ~strcmpi(ext, '.tif') && ~strcmpi(ext, '.tiff')
    filename = [baseName '.tif'];
end

fullpath = fullfile(pathname, filename);

hWaitbar = waitbar(0, 'Building OME payload...', 'Name', 'Saving OME-TIFF');
try
    result = odemis.buildRoiResult(appData, rowStart, rowEnd, colStart, colEnd, wavelengthRange);
    waitbar(0.4, hWaitbar, 'Writing four-image OME-TIFF...');
    summary = odemis.writeOdemisTiff(fullpath, result);
    close(hWaitbar);

    message = sprintf(['Saved %d pages (%s, %d x %d px)\n' ...
        '(%.1f - %.1f nm)\n\n%s'], ...
        summary.numPages, scopeWord, rowEnd - rowStart + 1, ...
        colEnd - colStart + 1, min(wavelengthRange), max(wavelengthRange), fullpath);

    if ~isempty(summary.warnings)
        message = sprintf('%s\n\nWarnings:\n%s', message, ...
            strjoin(summary.warnings, newline));
    end

    msgbox(message, 'OME-TIFF Saved');
catch ME
    if exist('hWaitbar', 'var') && ishandle(hWaitbar)
        close(hWaitbar);
    end
    uialert(fig, sprintf('Save error: %s', ME.message), 'Error', 'Icon', 'error');
end
end
