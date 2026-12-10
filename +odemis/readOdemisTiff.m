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
axisKind = 'wavelength';
axisLabel = 'Wavelength (nm)';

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

if ~axisIsReal && pages.isAngleResolved
    wavelengths = (1:numWavelengths)';
    axisKind = 'channel';
    axisLabel = 'Spectral channel (no calibration)';
    warning('odemis:angleResolvedNoCalibration', ...
        ['Angle-resolved dataset with %d frames but no wavelength calibration in the OME ' ...
        'metadata. Using the spectral channel index instead. Energy/wavelength values are ' ...
        'therefore not calibrated; calibrate externally before quantitative use.'], ...
        numWavelengths);
elseif ~axisIsReal
    error('odemis:noWavelengthAxis', ...
        ['Found %d spectral page(s) but could not recover a matching wavelength axis ' ...
        '(metadata provides %d value(s)). Refusing to synthesise a 400-800 nm axis, ' ...
        'which would produce physically meaningless results.'], ...
        numWavelengths, numel(wavelengths));
end

if pages.isAngleResolved
    acquisitionMode = 'angle-resolved';
else
    acquisitionMode = 'spectral';
end


firstLayer = imread(fullpath, pages.spectrumStart);
[spectralRows, spectralCols] = size(firstLayer);

available = odemis.availableMemoryBytes();

absoluteCap = 1.5 * 2^30;
if available > 0
    budget = min(available * 0.25, absoluteCap);
else
    budget = 0.5 * 2^30;
end
budget = max(budget, 0.25 * 2^30);

wavelengthStride = 1;
spatialScale = 1;

fullBytes = double(spectralRows) * double(spectralCols) * double(numWavelengths) * 2;

if fullBytes > budget
    originalFrames = numWavelengths;

    while true
        remainingFrames = ceil(originalFrames / wavelengthStride);
        remainingBytes = double(spectralRows) * double(spectralCols) * ...
            double(remainingFrames) * 2;
        if remainingBytes <= budget
            break;
        end
        wavelengthStride = wavelengthStride + 1;
        if wavelengthStride > originalFrames
            break;
        end
    end

    remainingFrames = ceil(numWavelengths / wavelengthStride);
    remainingBytes = double(spectralRows) * double(spectralCols) * ...
        double(remainingFrames) * 2;

    if remainingBytes > budget
        ratio = sqrt(remainingBytes / budget);
        spatialScale = max(2, ceil(ratio));
        spectralRows = max(1, round(spectralRows / spatialScale));
        spectralCols = max(1, round(spectralCols / spatialScale));
    end

    warning('odemis:cubeSubsampled', ...
        ['Cube needs %.2f GB, above the %.2f GB working budget. ' ...
        'Using every %d-th frame (%.1f%% of the spectral axis) at %.0f%% spatial scale. ' ...
        'Quantitative results reflect this reduced grid; increase the cap to keep more.'], ...
        fullBytes / 2^30, budget / 2^30, wavelengthStride, ...
        100 / wavelengthStride, 100 / spatialScale);
end

frameIndices = 1:wavelengthStride:numWavelengths;
numFrames = numel(frameIndices);

spectralCube = zeros(spectralRows, spectralCols, numFrames, 'uint16');
skipped = [];

for k = 1:numFrames
    frameIndex = frameIndices(k);
    layerIdx = pages.spectrumStart + frameIndex - 1;
    try
        layerData = imread(fullpath, layerIdx);
        if ~isequal(size(layerData), [spectralRows, spectralCols])
            layerData = imresize(layerData, [spectralRows, spectralCols]);
            if spatialScale == 1
                warning('odemis:layerResized', 'Page %d resized to match the reference dimensions.', layerIdx);
            end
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

if wavelengthStride > 1 || spatialScale > 1
    wavelengths = wavelengths(frameIndices);
    pages.spectrumCount = numFrames;
end

meta = odemis.parseOmeMetadata(omeXML);

data = struct();
data.subsampled = (wavelengthStride > 1 || spatialScale > 1);
data.wavelengthStride = wavelengthStride;
data.spatialScale = spatialScale;
data.frameIndices = frameIndices;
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
data.mode = acquisitionMode;
data.axisKind = axisKind;
data.axisLabel = axisLabel;
data.axisIsWavelength = strcmp(axisKind, 'wavelength');
data.meta = meta;
data.surveyMap = surveyMap;
data.concurrentMap = concurrentMap;
data.previewImage = previewImage;
data.totalIntensityMap = sum(spectralCube, 3);
data.spectra = odemis.cubeToSpectra(spectralCube, wavelengths);
end
