function summary = writeCroppedTiff(fullpath, cube, wavelengths, pixelSizeUm)
summary = struct();
summary.fullpath = fullpath;
summary.numPages = 0;
summary.bytes = 0;
summary.warnings = {};

cube = double(cube);
peak = max(cube(:));
if peak > 65535
    cube = cube * (65535 / peak);
    summary.warnings{end + 1} = sprintf( ...
        'Data exceeded uint16 range and was scaled by %.6f.', 65535 / peak);
end
cube = uint16(cube);

[rows, cols, nBands] = size(cube);
wavelengths = sort(wavelengths(:));

if numel(wavelengths) ~= nBands
    error('odemis:bandMismatch', ...
        'Wavelength count (%d) does not match cube depth (%d).', ...
        numel(wavelengths), nBands);
end

if ~isfinite(pixelSizeUm) || pixelSizeUm <= 0
    pixelSizeUm = 0.02;
end

xml = odemis.buildCroppedOmeXml(rows, cols, nBands, wavelengths, pixelSizeUm);

warnState = warning('off', 'MATLAB:imagesci:tiffmexutils:libtiffWarning');
cleanupObj = onCleanup(@() warning(warnState));

t = Tiff(fullpath, 'w8');

tags = struct();
tags.ImageLength = rows;
tags.ImageWidth = cols;
tags.Photometric = Tiff.Photometric.MinIsBlack;
tags.BitsPerSample = 16;
tags.SamplesPerPixel = 1;
tags.PlanarConfiguration = Tiff.PlanarConfiguration.Chunky;
tags.Compression = Tiff.Compression.None;
tags.Software = 'odemis-tiff-analyser-matlab';
tags.ResolutionUnit = Tiff.ResolutionUnit.Centimeter;
tags.XResolution = 1e4 / pixelSizeUm;
tags.YResolution = 1e4 / pixelSizeUm;
tags.SubFileType = 0;
tags.PageName = 'Spectrum with Spectrometer';

try
    for k = 1:nBands
        if k > 1
            t.writeDirectory();
        end
        if k == 1
            tags.ImageDescription = xml;
        else
            tags.ImageDescription = '';
        end
        t.setTag(tags);
        t.write(cube(:, :, k));
    end
catch writeError
    t.close();
    rethrow(writeError);
end

t.close();

summary.numPages = nBands;
info = dir(fullpath);
if ~isempty(info)
    summary.bytes = info.bytes;
end
end
