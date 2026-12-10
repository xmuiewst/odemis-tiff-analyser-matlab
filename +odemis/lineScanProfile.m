function profile = lineScanProfile(data, p1, p2, options)
if nargin < 4 || isempty(options)
    options = struct();
end

wavelengths = data.wavelengths(:);
cube = double(data.spectralCube);
[rows, cols, ~] = size(cube);

if isfield(options, 'band') && numel(options.band) == 2
    band = options.band;
else
    band = [min(wavelengths), max(wavelengths)];
end

inBand = wavelengths >= band(1) & wavelengths <= band(2);
if ~any(inBand)
    inBand = true(size(wavelengths));
end

bandCube = cube(:, :, inBand);
bandWl = wavelengths(inBand);
bandSignal = sum(bandCube, 3);

p1 = round(p1(:)');
p2 = round(p2(:)');
p1(1) = max(1, min(rows, p1(1)));
p1(2) = max(1, min(cols, p1(2)));
p2(1) = max(1, min(rows, p2(1)));
p2(2) = max(1, min(cols, p2(2)));

dx = p2(2) - p1(2);
dy = p2(1) - p1(1);
lengthPx = sqrt(dx ^ 2 + dy ^ 2);
steps = max(2, ceil(lengthPx) + 1);

t = linspace(0, 1, steps)';
rowPos = p1(1) + t * dy;
colPos = p1(2) + t * dx;

pixelSize = 0.020;
if isfield(data, 'meta') && isfield(data.meta, 'physicalSizeX') && ...
        numel(data.meta.physicalSizeX) >= 4 && isfinite(data.meta.physicalSizeX(4))
    pixelSize = data.meta.physicalSizeX(4);
end

distance_nm = t * lengthPx * pixelSize * 1000;

intensityProfile = interp2(bandSignal, colPos, rowPos, 'linear', NaN);
posX = interp2(ones(rows, cols), colPos, rowPos, 'linear', NaN) .* colPos;
posX = colPos;
posY = rowPos;

spectra = zeros(steps, numel(bandWl));
for k = 1:steps
    r = rowPos(k);
    c = colPos(k);
    r0 = floor(r); c0 = floor(c);
    r1 = min(rows, r0 + 1); c1 = min(cols, c0 + 1);
    r0 = max(1, r0); c0 = max(1, c0);
    fr = r - r0; fc = c - c0;
    fr = max(0, min(1, fr)); fc = max(0, min(1, fc));

    s00 = squeeze(bandCube(r0, c0, :));
    s01 = squeeze(bandCube(r0, c1, :));
    s10 = squeeze(bandCube(r1, c0, :));
    s11 = squeeze(bandCube(r1, c1, :));
    spectra(k, :) = (1 - fr) * (1 - fc) * s00' + (1 - fr) * fc * s01' + ...
        fr * (1 - fc) * s10' + fr * fc * s11';
end

peakWavelength = zeros(steps, 1);
centroid = zeros(steps, 1);
fwhm = zeros(steps, 1);
for k = 1:steps
    [~, idx] = max(spectra(k, :));
    if ~isempty(idx) && max(spectra(k, :)) > 0
        peakWavelength(k) = bandWl(idx);
    end
    total = sum(spectra(k, :));
    if total > 0
        centroid(k) = sum(spectra(k, :) .* bandWl') / total;
    end
    fwhm(k) = odemis.halfMaxWidth(bandWl, spectra(k, :)');
end

axInfo = odemis.axisInfo(data);
if strcmp(axInfo.mode, 'angle-resolved')
    distanceUnit = 'angle';
else
    distanceUnit = 'nm';
end

profile = struct();
profile.distanceUnit = distanceUnit;
profile.distance_nm = distance_nm;
profile.intensity = intensityProfile;
profile.peakWavelength = peakWavelength;
profile.centroid = centroid;
profile.fwhm = fwhm;
profile.wavelengths = bandWl;
profile.spectra = spectra;
profile.rowPos = rowPos;
profile.colPos = colPos;
profile.p1 = p1;
profile.p2 = p2;
profile.pixelSize_um = pixelSize;
profile.length_nm = lengthPx * pixelSize * 1000;
profile.band = band;
end
