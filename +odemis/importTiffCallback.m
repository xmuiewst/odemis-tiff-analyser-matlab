function importTiffCallback(ax, fig)
warnState = warning('off', 'MATLAB:imagesci:tiffmexutils:libtiffWarning');
cleanupObj = onCleanup(@() warning(warnState));

[filename, pathname] = uigetfile({'*.tif;*.tiff', 'TIFF Files (*.tif, *.tiff)'}, 'Select TIFF file');
if isequal(filename, 0) || isequal(pathname, 0)
    return;
end
fullpath = fullfile(pathname, filename);

try
    tiffInfo = imfinfo(fullpath);
    numLayers = length(tiffInfo);

    hWaitbar = waitbar(0, 'Reading TIFF file...', 'Name', 'Importing TIFF');

    t = Tiff(fullpath, 'r');
    omeXML = '';
    try
        omeXML = t.getTag('ImageDescription');
    catch
        warning('Could not read OME-XML metadata');
    end
    t.close();

    [imageTypes, ~] = odemis.analyzeTiffStructure(tiffInfo);

    previewIdx = find(contains(imageTypes, 'Composited image preview'), 1);
    surveyIdx = find(contains(imageTypes, 'Secondary electrons survey'), 1);
    concurrentIdx = find(contains(imageTypes, 'Secondary electrons concurrent'), 1);
    spectrumIdx = find(contains(imageTypes, 'Spectrum with Spectrometer'), 1);

    waitbar(0.1, hWaitbar, 'Reading preview image...');
    if ~isempty(previewIdx)
        previewImage = imread(fullpath, previewIdx);
        if size(previewImage, 3) == 3
            previewImage = rgb2gray(previewImage);
        end
        [~, ~] = size(previewImage);
    else
        previewImage = [];
        previewRows = 0;
        previewCols = 0;
    end

    waitbar(0.2, hWaitbar, 'Reading total intensity map...');
    if ~isempty(spectrumIdx)
        totalIntensityMap = imread(fullpath, spectrumIdx);
    else
        spectralLayers = find(~cellfun(@isempty, ...
            regexp(imageTypes, 'Spectrum|spectral', 'ignorecase')));
        if ~isempty(spectralLayers)
            spectrumIdx = spectralLayers(1);
            totalIntensityMap = imread(fullpath, spectrumIdx);
        else
            error('No spectral data layers found in TIFF file');
        end
    end

    if ~isempty(concurrentIdx)
        spectrumStartIdx = concurrentIdx + 1;
    else
        nonSpectralTypes = {'preview', 'survey', 'concurrent', 'secondary', 'composited'};
        nonSpectralLayers = find(contains(lower(imageTypes), nonSpectralTypes));
        if ~isempty(nonSpectralLayers)
            spectrumStartIdx = max(nonSpectralLayers) + 1;
        else
            spectrumStartIdx = max([previewIdx, surveyIdx, spectrumIdx]) + 1;
        end
    end

    spectrumStartIdx = max(spectrumStartIdx, 1);
    spectrumStartIdx = min(spectrumStartIdx, numLayers);

    numWavelengthLayers = numLayers - spectrumStartIdx + 1;
    if numWavelengthLayers <= 0
        error('TIFF file does not contain wavelength layers');
    end

    firstSpectrumLayer = imread(fullpath, spectrumStartIdx);
    [spectralRows, spectralCols] = size(firstSpectrumLayer);

    appData.spectralRows = spectralRows;
    appData.spectralCols = spectralCols;

    waitbar(0.4, hWaitbar, 'Reading wavelength intensity maps...');
    wavelengthIntensityMaps = zeros(spectralRows, spectralCols, numWavelengthLayers, 'uint16');

    resizedLayers = 0;
    problematicLayers = [];

    for layerIdx = spectrumStartIdx:numLayers
        layerNum = layerIdx - spectrumStartIdx + 1;
        try
            wavelengthData = imread(fullpath, layerIdx);
            [wlRows, wlCols] = size(wavelengthData);

            if wlRows ~= spectralRows || wlCols ~= spectralCols
                warning('Layer %d has different dimensions (%dx%d vs %dx%d). Attempting to resize.', ...
                    layerIdx, wlRows, wlCols, spectralRows, spectralCols);

                try
                    wavelengthData = imresize(wavelengthData, [spectralRows, spectralCols]);
                    resizedLayers = resizedLayers + 1;
                catch resizeError
                    warning('Failed to resize layer %d: %s. Skipping this layer.', ...
                        layerIdx, resizeError.message);
                    problematicLayers = [problematicLayers, layerIdx];
                    continue;
                end
            end

            wavelengthIntensityMaps(:, :, layerNum) = wavelengthData;

        catch readError
            warning('Error reading layer %d: %s. Skipping this layer.', ...
                layerIdx, readError.message);
            problematicLayers = [problematicLayers, layerIdx];
            continue;
        end

        if mod(layerNum, 50) == 0
            waitbar(0.4 + layerNum / numWavelengthLayers * 0.5, hWaitbar, ...
                sprintf('Reading wavelength %d/%d', layerNum, numWavelengthLayers));
        end
    end

    if ~isempty(problematicLayers)
        uialert(fig, sprintf('%d layers could not be read and were skipped.', ...
            length(problematicLayers)), 'Layer Read Warnings', 'Icon', 'warning');
    end

    if resizedLayers > 0
        uialert(fig, sprintf('%d layers were resized to match the reference dimensions.', ...
            resizedLayers), 'Layers Resized', 'Icon', 'info');
    end

    waitbar(0.9, hWaitbar, 'Extracting metadata...');
    wavelengthAxis = odemis.parseOmeXmlForWavelength(omeXML);

    if isempty(wavelengthAxis) || length(wavelengthAxis) ~= numWavelengthLayers
        warning('Wavelength axis from metadata does not match number of layers. Generating default axis.');

        wavelengthAxis = odemis.tryAlternativeWavelengthSources(omeXML, tiffInfo, numWavelengthLayers);

        if isempty(wavelengthAxis) || length(wavelengthAxis) ~= numWavelengthLayers
            wavelengthAxis = linspace(400, 800, numWavelengthLayers)';
            warning('Using default wavelength range: 400-800nm');
        end
    end

    waitbar(0.95, hWaitbar, 'Reconstructing spectral data...');
    spectraData = cell(spectralRows, spectralCols);

    for i = 1:spectralRows
        for j = 1:spectralCols
            intensities = double(squeeze(wavelengthIntensityMaps(i, j, :)));
            spectraData{i, j} = [wavelengthAxis, intensities];
        end
    end

    close(hWaitbar);

    appData = guidata(fig);
    appData.simulationData = struct( ...
        'totalIntensityMap', totalIntensityMap, ...
        'totalSpectra', {spectraData}, ...
        'isImportedTiff', true, ...
        'spectralRows', spectralRows, ...
        'spectralCols', spectralCols, ...
        'tiffInfo', tiffInfo, ...
        'problematicLayers', problematicLayers ...
        );
    appData.selectedPixelTotal = [1, 1];
    appData.importedTIFFInfo = sprintf('Imported: %s (%d layers, %d problematic)', ...
        filename, numLayers, length(problematicLayers));

    guidata(fig, appData);
    odemis.updateDisplays(fig);

    uialert(fig, 'TIFF imported successfully!', 'Success', 'Icon', 'success');

catch ME
    if exist('hWaitbar', 'var') && ishandle(hWaitbar)
        close(hWaitbar);
    end
    uialert(fig, sprintf('Import error: %s', ME.message), 'Error', 'Icon', 'error');
end
end
