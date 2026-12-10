function peaks = detectSpectrumPeaks(wavelengths, intensities, lookahead, minHeightRatio)
if nargin < 3 || isempty(lookahead)
    lookahead = 5;
end
if nargin < 4 || isempty(minHeightRatio)
    minHeightRatio = 0.05;
end

wavelengths = wavelengths(:);
intensities = intensities(:);
n = numel(intensities);

peaks = struct('index', {}, 'wavelength', {}, 'intensity', {});

if n < 3
    return;
end

peakValue = max(intensities);
if ~isfinite(peakValue) || peakValue <= 0
    return;
end

minHeight = peakValue * minHeightRatio;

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

    entry = struct('index', k, 'wavelength', wavelengths(k), 'intensity', intensities(k));
    peaks(end + 1) = entry;
end
end
