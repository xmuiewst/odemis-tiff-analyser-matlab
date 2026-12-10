function [map, info] = computeMappingCube(data, mode, options)
if nargin < 3 || isempty(options)
    options = struct();
end

map = [];
info = struct('kind', mode, 'label', mode, 'range', [], 'units', '', ...
    'plotMode', 'image', 'lines', {{}});

switch mode
    case 'intensity'
        [map, info] = localBandIntensity(data, options);

    case {'peak_wl', 'peak_wl_jet', 'peak_wl_turbo', 'peak_wl_hsv'}
        map = odemis.computePeakWavelengthMap(data);
        info.label = 'Peak Wavelength';
        info.units = 'nm';
        info.range = [min(data.wavelengths), max(data.wavelengths)];

    case 'fwhm'
        [map, info] = localPerPixel(data, 'halfmax', options);

    case 'fwhm_gauss'
        [map, info] = localPerPixel(data, 'gaussian', options);

    case 'fwhm_lorentz'
        [map, info] = localPerPixel(data, 'lorentzian', options);

    case 'peak_intensity'
        map = odemis.computePeakIntensityMap(data);
        info.label = 'Peak Intensity';
        info.units = 'counts';
        info.range = [];

    case 'centroid'
        map = odemis.computeCentroidMap(data);
        info.label = 'Spectral Centroid';
        info.units = 'nm';
        info.range = [min(data.wavelengths), max(data.wavelengths)];

    case 'band_ratio'
        [map, info] = localBandRatio(data, options);

    case 'integrated_top'
        map = odemis.computeIntegratedMap(data);
        info.label = 'Integrated Counts';
        info.units = 'counts';
        info.range = [];

    case 'fit_rsquare'
        [~, fitInfo] = localPerPixel(data, 'gaussian', options);
        map = fitInfo.rsquareMap;
        info = fitInfo;
        info.kind = 'fit_rsquare';
        info.label = 'Gaussian Fit R-squared';
        info.units = 'R^2';
        info.range = [0, 1];

    otherwise
        error('odemis:unknownMapping', 'Unknown mapping mode: %s', mode);
end
end

function [map, info] = localBandIntensity(data, options)
wavelengths = data.wavelengths(:);
if isfield(options, 'band') && numel(options.band) == 2
    band = options.band;
else
    band = [min(wavelengths), max(wavelengths)];
end

inBand = wavelengths >= band(1) & wavelengths <= band(2);
if ~any(inBand)
    inBand = true(size(wavelengths));
end

map = sum(double(data.spectralCube(:, :, inBand)), 3);
info = struct('kind', 'intensity', ...
    'label', sprintf('Band Intensity (%d-%d nm)', round(band(1)), round(band(2))), ...
    'range', [], 'units', 'counts', 'plotMode', 'image', 'lines', {{}});
end

function [map, info] = localPerPixel(data, method, options)
wavelengths = data.wavelengths(:);
cube = double(data.spectralCube);
[rows, cols, ~] = size(cube);

smoothWindow = 1;
if isfield(options, 'smoothWindow') && ~isempty(options.smoothWindow)
    smoothWindow = options.smoothWindow;
end

map = zeros(rows, cols);
mapR2 = zeros(rows, cols);

for i = 1:rows
    for j = 1:cols
        spectrum = squeeze(cube(i, j, :));
        if smoothWindow > 1
            spectrum = odemis.smoothSpectrum(spectrum, smoothWindow);
        end

        switch method
            case 'halfmax'
                value = odemis.halfMaxWidth(wavelengths, spectrum);
                map(i, j) = value;
            case 'gaussian'
                fit = odemis.nonlinearSpectrumFit(wavelengths, spectrum, 'gaussian');
                if fit.valid
                    map(i, j) = fit.fwhm;
                    mapR2(i, j) = fit.rsquare;
                end
            case 'lorentzian'
                fit = odemis.nonlinearSpectrumFit(wavelengths, spectrum, 'lorentzian');
                if fit.valid
                    map(i, j) = fit.fwhm;
                    mapR2(i, j) = fit.rsquare;
                end
        end
    end
end

label = sprintf('FWHM (%s)', method);
if strcmp(method, 'halfmax')
    label = 'FWHM (half-maximum)';
end

info = struct('kind', method, 'label', label, ...
    'range', [], 'units', 'nm', 'plotMode', 'image', 'lines', {{}});
info.rsquareMap = mapR2;
end

function [map, info] = localBandRatio(data, options)
wavelengths = data.wavelengths(:);
cube = double(data.spectralCube);

bandA = [400, 500];
bandB = [600, 700];
if isfield(options, 'ratioBands') && size(options.ratioBands, 1) == 2
    bandA = options.ratioBands(1, :);
    bandB = options.ratioBands(2, :);
end

maskA = wavelengths >= bandA(1) & wavelengths <= bandA(2);
maskB = wavelengths >= bandB(1) & wavelengths <= bandB(2);
if ~any(maskA), maskA = true(size(wavelengths)); end
if ~any(maskB), maskB = true(size(wavelengths)); end

sumA = sum(cube(:, :, maskA), 3);
sumB = sum(cube(:, :, maskB), 3);

map = zeros(size(sumA));
valid = sumB > 0;
map(valid) = sumA(valid) ./ sumB(valid);

info = struct('kind', 'band_ratio', ...
    'label', sprintf('Band Ratio %d-%d / %d-%d', round(bandA(1)), round(bandA(2)), ...
    round(bandB(1)), round(bandB(2))), ...
    'range', [], 'units', 'ratio', 'plotMode', 'image', 'lines', {{}});
end
