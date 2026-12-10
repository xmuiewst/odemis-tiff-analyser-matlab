function result = buildRoiResult(appData, rowStart, rowEnd, colStart, colEnd, wavelengthRange)
data = appData.simulationData;
cube = data.spectralCube;

[mapRows, mapCols, ~] = size(cube);

result = struct();
result.roiRows = rowEnd - rowStart + 1;
result.roiCols = colEnd - colStart + 1;

roiCube = cube(rowStart:rowEnd, colStart:colEnd, :);
wavelengths = data.wavelengths;

inBand = wavelengths >= wavelengthRange(1) & wavelengths <= wavelengthRange(2);
if ~any(inBand)
    inBand = true(size(wavelengths));
end

result.spectralCube = roiCube;
result.wavelengths = wavelengths;

bandMap = sum(double(roiCube(:, :, inBand)), 3);
result.previewMap = bandMap;
result.surveyMap = odemis.cropSemLayer(data, 'surveyMap', rowStart, rowEnd, ...
    colStart, colEnd, mapRows, mapCols);
result.concurrentMap = odemis.cropSemLayer(data, 'concurrentMap', rowStart, rowEnd, ...
    colStart, colEnd, mapRows, mapCols);
result.previewImage = odemis.cropPreviewImage(data, rowStart, rowEnd, colStart, colEnd, ...
    mapRows, mapCols);

pixelSize = 0.020;
if isfield(data, 'meta') && isfield(data.meta, 'physicalSizeX') && ...
        numel(data.meta.physicalSizeX) >= 4 && isfinite(data.meta.physicalSizeX(4))
    pixelSize = data.meta.physicalSizeX(4);
end
result.pixelSizeX_um = pixelSize;
result.pixelSizeY_um = pixelSize;

result.surveyPixelSize_um = pixelSize;
result.compositedPixelSize_um = pixelSize;
if isfield(data, 'meta')
    if isfield(data.meta, 'physicalSizeX') && numel(data.meta.physicalSizeX) >= 2 && ...
            isfinite(data.meta.physicalSizeX(2))
        result.surveyPixelSize_um = data.meta.physicalSizeX(2);
    end
    if isfield(data.meta, 'physicalSizeX') && numel(data.meta.physicalSizeX) >= 1 && ...
            isfinite(data.meta.physicalSizeX(1))
        result.compositedPixelSize_um = data.meta.physicalSizeX(1);
    end
end

result.positionX = 0;
result.positionY = 0;
if isfield(data, 'meta') && isfield(data.meta, 'positionX') && ...
        numel(data.meta.positionX) >= 4 && isfinite(data.meta.positionX(4))
    result.positionX = data.meta.positionX(4);
end
if isfield(data, 'meta') && isfield(data.meta, 'positionY') && ...
        numel(data.meta.positionY) >= 4 && isfinite(data.meta.positionY(4))
    result.positionY = data.meta.positionY(4);
end

meta = struct();
if isfield(data, 'meta')
    meta = data.meta;
end

if isfield(data, 'tiffInfo') && numel(data.tiffInfo) >= 4
    info = data.tiffInfo;
    if isfield(info(2), 'XResolution') && ~isempty(info(2).XResolution)
        meta.surveyResolution = [info(2).XResolution, info(2).YResolution];
    end
    if isfield(info(4), 'XResolution') && ~isempty(info(4).XResolution)
        meta.spectrumResolution = [info(4).XResolution, info(4).YResolution];
    end
    if isfield(info(2), 'Make')
        meta.makeSurvey = info(2).Make;
    end
    if isfield(info(2), 'Model')
        meta.modelSurvey = info(2).Model;
    end
    if isfield(info(4), 'Make')
        meta.makeSpectrum = info(4).Make;
    end
    if isfield(info(4), 'Model')
        meta.modelSpectrum = info(4).Model;
    end
    if isfield(info(2), 'Software') && ~isempty(info(2).Software)
        meta.software = info(2).Software;
    end
end

result.meta = meta;
end
