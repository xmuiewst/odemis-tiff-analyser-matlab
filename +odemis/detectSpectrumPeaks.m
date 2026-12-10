function peaks = detectSpectrumPeaks(wavelengths, intensities, lookahead, minHeightRatio, minProminenceRatio)
if nargin < 3 || isempty(lookahead)
    lookahead = 5;
end
if nargin < 4 || isempty(minHeightRatio)
    minHeightRatio = 0.05;
end
if nargin < 5 || isempty(minProminenceRatio)
    minProminenceRatio = 0.05;
end

wavelengths = wavelengths(:);
intensities = double(intensities(:));
n = numel(intensities);

peaks = struct('index', {}, 'wavelength', {}, 'intensity', {}, 'prominence', {});

if n < 5
    return;
end

peakValue = max(intensities);
if ~isfinite(peakValue) || peakValue <= 0
    return;
end

noiseSigma = localNoiseSigma(intensities);
noiseFloor = 5 * noiseSigma;

minHeight = peakValue * minHeightRatio;
threshold = max(peakValue * minProminenceRatio, noiseFloor);

for k = 2:n - 1
    if intensities(k) <= minHeight
        continue;
    end

    lo = max(1, k - lookahead);
    hi = min(n, k + lookahead);

    neighbourhood = intensities(lo:hi);
    if intensities(k) < max(neighbourhood)
        continue;
    end

    if intensities(k) == max(neighbourhood) && sum(neighbourhood == intensities(k)) > 1
        firstHit = find(neighbourhood == intensities(k), 1);
        if lo + firstHit - 1 ~= k
            continue;
        end
    end

    prominence = localProminence(intensities, k);
    if prominence < threshold
        continue;
    end

    entry = struct('index', k, 'wavelength', wavelengths(k), ...
        'intensity', intensities(k), 'prominence', prominence);
    peaks(end + 1) = entry;
end
end

function sigma = localNoiseSigma(y)
n = numel(y);
sigma = 0;
if n < 15
    return;
end

windowLength = 2 * floor(n / 30) + 1;
windowLength = max(11, min(windowLength, 51));
if mod(windowLength, 2) == 0
    windowLength = windowLength + 1;
end
if windowLength >= n
    windowLength = n - 1 + mod(n, 2);
end
if windowLength < 5
    return;
end

kernel = hann(windowLength);
kernel = kernel / sum(kernel);
padded = [flipud(y(1:windowLength)); y; flipud(y(end - windowLength + 1:end))];
smoothed = conv(padded, kernel, 'same');
smoothed = smoothed(windowLength + 1:windowLength + n);

residual = y - smoothed;
centred = residual - median(residual);
madValue = median(abs(centred));
candidate = 1.4826 * madValue;

if isfinite(candidate) && candidate > 0
    sigma = candidate;
end
end

function value = localProminence(y, idx)
n = numel(y);
peakHeight = y(idx);

leftBase = peakHeight;
for k = idx - 1:-1:1
    if y(k) > peakHeight
        break;
    end
    if y(k) < leftBase
        leftBase = y(k);
    end
end

rightBase = peakHeight;
for k = idx + 1:n
    if y(k) > peakHeight
        break;
    end
    if y(k) < rightBase
        rightBase = y(k);
    end
end

value = peakHeight - max(leftBase, rightBase);
end