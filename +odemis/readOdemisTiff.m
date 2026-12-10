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
    error('No spectral pages found in TIFF file');
end

firstLayer = imread(fullpath, pages.spectrumStart);
[spectralRows, spectralCols] = size(firstLayer);

wavelengths = odemis.parseChannelWavelengths(omeXML);
numWavelengths = pages.spectrumCount;

if numel(wavelengths) ~= numWavelengths
    fallback = odemis.parseOmeXmlForWavelength(omeXML);
    if numel(fallback) == numWavelengths
        wavelengths = fallback(:);
    else
        wavelengths = linspace(400, 800, numWavelengths)';
        warning('odemis:defaultWavelengthAxis', ...
            'Could not recover a wavelength axis matching %d spectral pages; using 400-800 nm.', ...
            numWavelengths);
    end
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
