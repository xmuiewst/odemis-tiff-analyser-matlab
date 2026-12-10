function data = readOdemisTiff(fullpath)
tiffInfo = imfinfo(fullpath);
numLayers = numel(tiffInfo);

t = Tiff(fullpath, 'r');
try
    omeXML = t.getTag('ImageDescription');
catch
    omeXML = '';
end
t.close();

imageTypes = cell(numLayers, 1);
for k = 1:numLayers
    if isfield(tiffInfo(k), 'PageName') && ~isempty(tiffInfo(k).PageName)
        imageTypes{k} = tiffInfo(k).PageName;
    else
        imageTypes{k} = sprintf('Layer_%d', k);
    end
end

pages = odemis.locateSpectralPages(imageTypes);

if pages.spectrumCount <= 0
    error('odemis:noSpectralData', ...
        ['This TIFF has no spectral pages (found %d pages, none named "Spectrum"). ' ...
        'It looks like an imaging-only CL dataset, not a spectral stack.'], numLayers);
end

wavelengths = odemis.parseChannelWavelengths(omeXML);
numWavelengths = pages.spectrumCount;

axisIsReal = numel(wavelengths) == numWavelengths;

if ~axisIsReal
    fallback = odemis.parseOmeXmlForWavelength(omeXML);
    if numel(fallback) == numWavelengths
        wavelengths = fallback(:);
        axisIsReal = true;
    end
end

if ~axisIsReal && ~pages.confident
    error('odemis:notSpectralStack', ...
        ['No unambiguous spectral stack in this TIFF: %d candidate page(s) but no page is named ' ...
        '"Spectrum", and no per-channel wavelength metadata was found. ' ...
        'Refusing to synthesise a wavelength axis.'], numWavelengths);
end

if ~axisIsReal
    error('odemis:noWavelengthAxis', ...
        ['Found %d spectral page(s) but could not recover a matching wavelength axis ' ...
        '(metadata provides %d value(s)). Refusing to synthesise a 400-800 nm axis, ' ...
        'which would produce physically meaningless results.'], ...
        numWavelengths, numel(wavelengths));
end

firstLayer = imread(fullpath, pages.spectrumStart);
[spectralRows, spectralCols] = size(firstLayer);

bytesNeeded = double(spectralRows) * double(spectralCols) * double(numWavelengths) * 2;
bytesPerPixel = double(spectralRows) * double(spectralCols) * 2;
bytesNeeded = bytesNeeded + bytesPerPixel * double(numWavelengths) * 4;

available = odemis.availableMemoryBytes();
if available > 0 && bytesNeeded > available * 0.6
    error('odemis:cubeTooLarge', ...
        ['This dataset needs about %.1f GB for the spectral cube (%dx%dx%d, uint16), ' ...
        'but only %.1f GB appears available. Crop the acquisition or analyse a sub-region ' ...
        'in ODEMIS first.'], ...
        bytesNeeded / 2^30, spectralRows, spectralCols, numWavelengths, available / 2^30);
end

spectralCube = zeros(spectralRows, spectralCols, numWavelengths, 'uint16');
skipped = [];

for k = 1:numWavelengths
    layerIdx = pages.spectrumStart + k - 1;
    try
        layerData = imread(fullpath, layerIdx);
        if ~isequal(size(layerData), [spectralRows, spectralCols])
            layerData = imresize(layerData, [spectralRows, spectralCols]);
            warning('odemis:layerResized', 'Page %d resized to match the reference dimensions.', layerIdx);
        end
        spectralCube(:, :, k) = layerData;
    catch readError
        warning('odemis:layerSkipped', 'Page %d could not be read: %s', layerIdx, readError.message);
        skipped(end + 1) = layerIdx;
    end
end

surveyMap = [];
if pages.survey > 0
    try
        surveyMap = imread(fullpath, pages.survey);
    catch
        surveyMap = [];
    end
end

concurrentMap = [];
if pages.concurrent > 0
    try
        concurrentMap = imread(fullpath, pages.concurrent);
    catch
        concurrentMap = [];
    end
end

previewImage = [];
if pages.preview > 0
    try
        previewImage = imread(fullpath, pages.preview);
    catch
        previewImage = [];
    end
end

meta = odemis.parseOmeMetadata(omeXML);

data = struct();
data.fullpath = fullpath;
data.omeXML = omeXML;
data.tiffInfo = tiffInfo;
data.imageTypes = imageTypes;
data.pages = pages;
data.wavelengths = wavelengths;
data.spectralCube = spectralCube;
data.spectralRows = spectralRows;
data.spectralCols = spectralCols;
data.numWavelengths = numWavelengths;
data.numLayers = numLayers;
data.skippedPages = skipped;
data.meta = meta;
data.surveyMap = surveyMap;
data.concurrentMap = concurrentMap;
data.previewImage = previewImage;
data.totalIntensityMap = sum(spectralCube, 3);
data.spectra = odemis.cubeToSpectra(spectralCube, wavelengths);
end
