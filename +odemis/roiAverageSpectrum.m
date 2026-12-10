function stats = roiAverageSpectrum(data, rowRange, colRange, options)
if nargin < 4 || isempty(options)
    options = struct();
end

wavelengths = data.wavelengths(:);
cube = double(data.spectralCube);
[rows, cols, ~] = size(cube);

rowRange = sort(rowRange);
colRange = sort(colRange);
rowRange(1) = max(1, rowRange(1));
colRange(1) = max(1, colRange(1));
rowRange(2) = min(rows, rowRange(2));
colRange(2) = min(cols, colRange(2));

subCube = cube(rowRange(1):rowRange(2), colRange(1):colRange(2), :);
[nr, nc, ~] = size(subCube);
flat = reshape(subCube, nr * nc, numel(wavelengths));

meanSpectrum = mean(flat, 1)';
medianSpectrum = median(flat, 1)';
stdSpectrum = std(flat, 0, 1)';
totalSpectrum = sum(flat, 1)';

stats = struct();
stats.wavelengths = wavelengths;
stats.meanSpectrum = meanSpectrum;
stats.medianSpectrum = medianSpectrum;
stats.stdSpectrum = stdSpectrum;
stats.totalSpectrum = totalSpectrum;
stats.pixelCount = nr * nc;
stats.rowRange = rowRange;
stats.colRange = colRange;

stats.peakWavelength = NaN;
stats.peakIntensity = NaN;
if max(meanSpectrum) > 0
    [stats.peakIntensity, idx] = max(meanSpectrum);
    stats.peakWavelength = wavelengths(idx);
end

stats.centroid = NaN;
total = sum(meanSpectrum);
if total > 0
    stats.centroid = sum(meanSpectrum .* wavelengths) / total;
end

[stats.fwhm, ~] = odemis.halfMaxWidth(wavelengths, meanSpectrum);

stats.gaussianFit = odemis.nonlinearSpectrumFit(wavelengths, meanSpectrum, 'gaussian');
stats.lorentzianFit = odemis.nonlinearSpectrumFit(wavelengths, meanSpectrum, 'lorentzian');
stats.multiPeakGaussian = odemis.fitMultiPeakSpectrum(wavelengths, meanSpectrum, 'gaussian', 4);
stats.multiPeakLorentzian = odemis.fitMultiPeakSpectrum(wavelengths, meanSpectrum, 'lorentzian', 4);

smoothWindow = 1;
if isfield(options, 'smoothWindow') && ~isempty(options.smoothWindow)
    smoothWindow = options.smoothWindow;
end
if smoothWindow > 1
    smoothed = odemis.smoothSpectrum(meanSpectrum, smoothWindow);
else
    smoothed = meanSpectrum;
end
stats.peaks = odemis.detectSpectrumPeaks(wavelengths, smoothed, 8, 0.08);
end
