function importTiffCallback(ax, fig)
warnState = warning('off', 'MATLAB:imagesci:tiffmexutils:libtiffWarning');
cleanupObj = onCleanup(@() warning(warnState));

[filename, pathname] = uigetfile({'*.tif;*.tiff;*.ome.tiff', 'TIFF Files (*.tif, *.tiff, *.ome.tiff)'}, ...
    'Select TIFF file');
if isequal(filename, 0) || isequal(pathname, 0)
    return;
end
fullpath = fullfile(pathname, filename);

hWaitbar = waitbar(0, 'Reading TIFF file...', 'Name', 'Importing TIFF');
try
    waitbar(0.3, hWaitbar, 'Decoding OME metadata and spectral pages...');
    data = odemis.readOdemisTiff(fullpath);

    waitbar(0.8, hWaitbar, 'Building displays...');
    close(hWaitbar);

    appData = guidata(fig);
    appData.simulationData = struct( ...
        'totalIntensityMap', data.totalIntensityMap, ...
        'totalSpectra', {data.spectra}, ...
        'isImportedTiff', true, ...
        'spectralRows', data.spectralRows, ...
        'spectralCols', data.spectralCols, ...
        'numWavelengths', data.numWavelengths, ...
        'wavelengths', data.wavelengths, ...
        'spectralCube', data.spectralCube, ...
        'tiffInfo', data.tiffInfo, ...
        'meta', data.meta, ...
        'pages', data.pages ...
        );
    appData.selectedPixelTotal = [1, 1];
    appData.skippedPages = data.skippedPages;

    minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
    maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
    wlMin = floor(data.wavelengths(1));
    wlMax = ceil(data.wavelengths(end));
    if ~isempty(minSlider)
        minSlider.Limits = [wlMin, wlMax];
        minSlider.Value = wlMin;
    end
    if ~isempty(maxSlider)
        maxSlider.Limits = [wlMin, wlMax];
        maxSlider.Value = wlMax;
    end

    appData.importedTIFFInfo = sprintf('Imported: %s (%d pages, %d wavelengths, %d skipped)', ...
        filename, data.numLayers, data.numWavelengths, numel(data.skippedPages));

    guidata(fig, appData);
    odemis.updateDisplays(fig);

    message = sprintf('Imported %d pages, %d wavelengths (%.1f-%.1f nm).', ...
        data.numLayers, data.numWavelengths, data.wavelengths(1), data.wavelengths(end));
    if ~isempty(data.skippedPages)
        message = sprintf('%s %d pages were skipped.', message, numel(data.skippedPages));
    end
    uialert(fig, message, 'TIFF Imported', 'Icon', 'success');

catch ME
    if exist('hWaitbar', 'var') && ishandle(hWaitbar)
        close(hWaitbar);
    end
    uialert(fig, sprintf('Import error: %s', ME.message), 'Error', 'Icon', 'error');
end
end
