function [width, center] = halfMaxWidth(wavelengths, intensities)
width = 0;
center = NaN;

if isempty(wavelengths) || isempty(intensities)
    return;
end

wavelengths = wavelengths(:);
intensities = double(intensities(:));

baseline = odemis.estimateBaseline(intensities);
signal = intensities - baseline;
peakValue = max(signal);
if ~isfinite(peakValue) || peakValue <= 0
    return;
end

[~, peakIdx] = max(signal);
halfMax = peakValue / 2;
n = numel(signal);

leftIdx = peakIdx;
while leftIdx > 1 && signal(leftIdx) > halfMax
    leftIdx = leftIdx - 1;
end

rightIdx = peakIdx;
while rightIdx < n && signal(rightIdx) > halfMax
    rightIdx = rightIdx + 1;
end

if leftIdx > 1 && rightIdx < n
    leftWl = interpolateCrossing(wavelengths(leftIdx), signal(leftIdx), ...
        wavelengths(leftIdx + 1), signal(leftIdx + 1), halfMax);
    rightWl = interpolateCrossing(wavelengths(rightIdx - 1), signal(rightIdx - 1), ...
        wavelengths(rightIdx), signal(rightIdx), halfMax);
    width = rightWl - leftWl;
else
    width = wavelengths(rightIdx) - wavelengths(leftIdx);
end

center = wavelengths(peakIdx);
end

function x = interpolateCrossing(x1, y1, x2, y2, target)
if y2 == y1
    x = (x1 + x2) / 2;
    return;
end
x = x1 + (target - y1) * (x2 - x1) / (y2 - y1);
end
