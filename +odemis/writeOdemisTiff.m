function summary = writeOdemisTiff(fullpath, result)
summary = struct();
summary.fullpath = fullpath;
summary.numPages = 0;
summary.bytes = 0;
summary.warnings = {};

warnState = warning('off', 'MATLAB:imagesci:tiffmexutils:libtiffWarning');
cleanupObj = onCleanup(@() warning(warnState));

meta = struct();
if isfield(result, 'meta')
    meta = result.meta;
end

roiRows = result.roiRows;
roiCols = result.roiCols;
numWavelengths = numel(result.wavelengths);

spectralCube = double(result.spectralCube);
peak = max(spectralCube(:));
if peak > 65535
    spectralCube = spectralCube * (65535 / peak);
    summary.warnings{end + 1} = sprintf( ...
        'Spectral data exceeded uint16 range and was scaled by %.6f.', 65535 / peak);
end
spectralCube = uint16(spectralCube);

previewImage = [];
if isfield(result, 'previewImage')
    previewImage = result.previewImage;
end

[previewRgb, previewRows, previewCols] = localPreparePreview( ...
    previewImage, result.previewMap, roiRows, roiCols);

surveyMap = result.surveyMap;
surveyRows = roiRows;
surveyCols = roiCols;
if isempty(surveyMap)
    surveyMap = sum(double(spectralCube), 3);
    summary.warnings{end + 1} = ...
        'Source file has no SEM survey page; a band projection was written instead.';
else
    surveyMap = odemis.scaleToUint16(surveyMap, summary);
    [surveyRows, surveyCols] = size(surveyMap);
end

concurrentMap = result.concurrentMap;
concurrentRows = roiRows;
concurrentCols = roiCols;
if isempty(concurrentMap)
    concurrentMap = sum(double(spectralCube), 3);
    summary.warnings{end + 1} = ...
        'Source file has no concurrent SEM page; a band projection was written instead.';
else
    concurrentMap = odemis.scaleToUint16(concurrentMap, summary);
    [concurrentRows, concurrentCols] = size(concurrentMap);
end

omeXML = odemis.buildOmeXml(result, meta);

surveyRes = [xresolutionFromMicrons(result.pixelSizeX_um), ...
    xresolutionFromMicrons(result.pixelSizeY_um)];
if isfield(meta, 'surveyResolution') && numel(meta.surveyResolution) == 2 && ...
        all(isfinite(meta.surveyResolution)) && all(meta.surveyResolution > 0)
    surveyRes = meta.surveyResolution;
end

spectrumRes = [500000, 500000];
if isfield(meta, 'spectrumResolution') && numel(meta.spectrumResolution) == 2 && ...
        all(isfinite(meta.spectrumResolution)) && all(meta.spectrumResolution > 0)
    spectrumRes = meta.spectrumResolution;
end

makeSurvey = 'pcie-6251';
modelSurvey = ['Unknown (driver 3.2-38-gd05792c6a-dirty ' ...
    '(driver ni_pcimio v0.7.76, linux 5.4.0))'];
makeSpectrum = 'Andor Newton DU920P_BU2 (s/n: 26340)';
modelSpectrum = ['PCB: 0/0, firmware: 20.24, EPROM: 0/0 ' ...
    '(driver driver: ''0.0.0.0'', SDK: ''2.104.30000.0'')'];
if isfield(meta, 'makeSurvey') && ~isempty(meta.makeSurvey)
    makeSurvey = meta.makeSurvey;
end
if isfield(meta, 'modelSurvey') && ~isempty(meta.modelSurvey)
    modelSurvey = meta.modelSurvey;
end
if isfield(meta, 'makeSpectrum') && ~isempty(meta.makeSpectrum)
    makeSpectrum = meta.makeSpectrum;
end
if isfield(meta, 'modelSpectrum') && ~isempty(meta.modelSpectrum)
    modelSpectrum = meta.modelSpectrum;
end

xPos = 0;
yPos = 0;
if isfinite(result.positionX), xPos = abs(result.positionX); end
if isfinite(result.positionY), yPos = abs(result.positionY); end

software = 'Odemis 3.2-38-gd05792c6a-dirty';
if isfield(meta, 'software') && ~isempty(meta.software)
    software = meta.software;
end
dateTime = datestr(now, 'yyyy:mm:dd HH:MM:SS');

t = Tiff(fullpath, 'w8');
try
    tags = struct();
    tags.ImageLength = previewRows;
    tags.ImageWidth = previewCols;
    tags.Photometric = Tiff.Photometric.RGB;
    tags.BitsPerSample = 8;
    tags.SampleFormat = Tiff.SampleFormat.UInt;
    tags.SamplesPerPixel = 3;
    tags.PlanarConfiguration = Tiff.PlanarConfiguration.Chunky;
    tags.Compression = Tiff.Compression.LZW;
    tags.Software = software;
    tags.ResolutionUnit = Tiff.ResolutionUnit.Inch;
    tags.ImageDescription = omeXML;
    tags.SubFileType = 1;
    tags.PageName = 'Composited image';
    tags.DateTime = dateTime;
    t.setTag(tags);
    t.write(previewRgb);

    t.writeDirectory();
    tags = struct();
    tags.ImageLength = surveyRows;
    tags.ImageWidth = surveyCols;
    tags.Photometric = Tiff.Photometric.MinIsBlack;
    tags.BitsPerSample = 16;
    tags.SampleFormat = Tiff.SampleFormat.UInt;
    tags.SamplesPerPixel = 1;
    tags.PlanarConfiguration = Tiff.PlanarConfiguration.Chunky;
    tags.Compression = Tiff.Compression.LZW;
    tags.Software = software;
    tags.ResolutionUnit = Tiff.ResolutionUnit.Centimeter;
    tags.XResolution = surveyRes(1);
    tags.YResolution = surveyRes(2);
    tags.SubFileType = 0;
    tags.Make = makeSurvey;
    tags.Model = modelSurvey;
    tags.PageName = 'Secondary electrons survey';
    tags.XPosition = xPos;
    tags.YPosition = yPos;
    tags.DateTime = dateTime;
    t.setTag(tags);
    t.write(surveyMap);

    t.writeDirectory();
    tags.ImageLength = concurrentRows;
    tags.ImageWidth = concurrentCols;
    tags.PageName = 'Secondary electrons concurrent';
    t.setTag(tags);
    t.write(concurrentMap);

    for k = 1:numWavelengths
        t.writeDirectory();
        tags.XResolution = spectrumRes(1);
        tags.YResolution = spectrumRes(2);
        tags.Make = makeSpectrum;
        tags.Model = modelSpectrum;
        tags.PageName = 'Spectrum with Spectrometer';
        tags.XPosition = xPos;
        tags.YPosition = yPos;
        t.setTag(tags);
        t.write(spectralCube(:, :, k));
    end

    summary.numPages = 3 + numWavelengths;
catch writeError
    t.close();
    rethrow(writeError);
end

t.close();

info = dir(fullpath);
if ~isempty(info)
    summary.bytes = info.bytes;
end
end

function [rgb, rows, cols] = localPreparePreview(previewImage, previewMap, roiRows, roiCols)
if ~isempty(previewImage)
    if size(previewImage, 3) == 3
        rgb = uint8(previewImage);
    else
        gray = double(previewImage);
        peak = max(gray(:));
        if peak > 0
            gray = gray / peak * 255;
        end
        rgb = repmat(uint8(gray), 1, 1, 3);
    end
    [rows, cols, ~] = size(rgb);
    return;
end

if isempty(previewMap)
    rgb = zeros(roiRows, roiCols, 3, 'uint8');
else
    data = double(previewMap);
    peak = max(data(:));
    if peak > 0
        data = data / peak * 255;
    end
    rgb = repmat(uint8(data), 1, 1, 3);
end
[rows, cols, ~] = size(rgb);
end

function res = xresolutionFromMicrons(pixelSize_um)
if isfinite(pixelSize_um) && pixelSize_um > 0
    res = 1 / pixelSize_um * 25400;
else
    res = 500000;
end
end
