function smoothed = smoothSpectrum(intensities, windowLength)
intensities = intensities(:);

if nargin < 2 || isempty(windowLength)
    windowLength = 11;
end

windowLength = max(1, round(windowLength));
if mod(windowLength, 2) == 0
    windowLength = windowLength + 1;
end

n = numel(intensities);
if n < 3 || windowLength < 3
    smoothed = intensities;
    return;
end

windowLength = min(windowLength, n - 1 + mod(n, 2));
if mod(windowLength, 2) == 0
    windowLength = windowLength - 1;
end
if windowLength < 3
    smoothed = intensities;
    return;
end

kernel = hann(windowLength);
kernel = kernel / sum(kernel);

padded = [flipud(intensities(1:windowLength)); intensities; flipud(intensities(end - windowLength + 1:end))];
smoothed = conv(padded, kernel, 'same');
smoothed = smoothed(windowLength + 1:windowLength + n);
end
