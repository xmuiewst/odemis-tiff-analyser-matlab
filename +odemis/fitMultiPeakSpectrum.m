function result = fitMultiPeakSpectrum(wavelengths, intensities, model, maxPeaks)
if nargin < 3 || isempty(model)
    model = 'gaussian';
end
if nargin < 4 || isempty(maxPeaks)
    maxPeaks = 4;
end

result = struct('peaks', [], 'baseline', 0, 'rsquare', NaN, ...
    'model', model, 'fitted', [], 'valid', false);

wavelengths = double(wavelengths(:));
intensities = double(intensities(:));

n = numel(wavelengths);
if n < 12 || numel(intensities) ~= n
    return;
end

span = max(wavelengths) - min(wavelengths);
if ~isfinite(span) || span <= 0
    return;
end

resolution = median(diff(wavelengths));
if ~isfinite(resolution) || resolution <= 0
    resolution = span / max(1, n - 1);
end

baseline0 = odemis.estimateBaseline(intensities);
signal = intensities - baseline0;
if max(signal) <= 0
    return;
end

smoothed = odemis.smoothSpectrum(signal, 9);
candidateCount = localCountPeaks(wavelengths, smoothed, maxPeaks);

best = [];
bestBic = Inf;

tries = unique([candidateCount - 1, candidateCount, candidateCount + 1]);
tries = tries(tries >= 1 & tries <= maxPeaks);

nPoints = numel(wavelengths);
totalVariance = sum((intensities - mean(intensities)) .^ 2);

for numPeaks = tries
    attempt = localFitWithCount(wavelengths, intensities, smoothed, model, ...
        numPeaks, span, resolution);
    if ~attempt.valid
        continue;
    end

    rss = (1 - attempt.rsquare) * totalVariance;
    if rss <= 0
        rss = eps;
    end
    numParams = 3 * numPeaks + 1;
    bic = nPoints * log(rss / nPoints) + numParams * log(nPoints);

    if bic < bestBic
        bestBic = bic;
        best = attempt;
    end
end

if isempty(best)
    single = odemis.nonlinearSpectrumFit(wavelengths, intensities, model);
    if single.valid
        peaks = struct('center', single.center, 'fwhm', single.fwhm, ...
            'amplitude', single.amplitude, 'area', single.amplitude * single.fwhm * 1.0645);
        result.peaks = peaks;
        result.baseline = single.baseline;
        result.rsquare = single.rsquare;
        result.fitted = localEvaluate(peaks, single.baseline, wavelengths, model);
        result.valid = true;
    end
    return;
end

result.peaks = best.peaks;
result.baseline = best.baseline;
result.rsquare = best.rsquare;
result.fitted = best.fitted;
result.valid = true;
end

function count = localCountPeaks(x, y, maxPeaks)
count = 1;
candidates = odemis.detectSpectrumPeaks(x, y, 6, 0.08);
if ~isempty(candidates)
    count = min(maxPeaks, numel(candidates));
end
end

function attempt = localFitWithCount(x, y, smoothed, model, numPeaks, span, resolution)
attempt = struct('peaks', [], 'baseline', 0, 'rsquare', NaN, 'fitted', [], 'valid', false);

[npeaks, centers0, widths0] = localMatchingPursuit(x, smoothed, numPeaks, resolution, span);
if npeaks ~= numPeaks
    return;
end

minWidth = max(resolution, span / 500);
maxWidth = span;
minCenter = min(x);
maxCenter = max(x);

q0 = zeros(2 * numPeaks, 1);
for k = 1:numPeaks
    q0(2 * k - 1) = localToUnit(centers0(k), minCenter, maxCenter);
    q0(2 * k) = localToLogUnit(widths0(k), minWidth, maxWidth);
end

objective = @(q) localResidual(q, x, y, model, numPeaks, ...
    minCenter, maxCenter, minWidth, maxWidth);

options = optimset('Display', 'off', 'MaxFunEvals', 400 * numPeaks, ...
    'MaxIter', 250 * numPeaks, 'TolFun', 1e-11, 'TolX', 1e-11);

try
    qBest = q0;
    resBest = objective(q0);
    q = fminsearch(objective, q0, options);
    resNew = objective(q);
    if resNew < resBest
        qBest = q;
        resBest = resNew;
    end
catch
    qBest = q0;
end

[residual, centers, widths, amplitudes, baseline] = localResidual(qBest, ...
    x, y, model, numPeaks, minCenter, maxCenter, minWidth, maxWidth);

peaks = repmat(struct('center', NaN, 'fwhm', NaN, 'amplitude', NaN, 'area', NaN), numPeaks, 1);
for k = 1:numPeaks
    peaks(k).center = centers(k);
    peaks(k).fwhm = widths(k);
    peaks(k).amplitude = amplitudes(k);
    peaks(k).area = amplitudes(k) * widths(k) * localAreaFactor(model);
end

[~, order] = sort([peaks.center]);
peaks = peaks(order);

total = sum((y - mean(y)) .^ 2);
if total > 0
    attempt.rsquare = 1 - residual / total;
end

attempt.peaks = peaks;
attempt.baseline = baseline;
attempt.fitted = localEvaluate(peaks, baseline, x, model);
attempt.valid = true;
end

function [found, centers, widths] = localMatchingPursuit(x, y, numPeaks, resolution, span)
found = 0;
centers = zeros(numPeaks, 1);
widths = zeros(numPeaks, 1);

residual = y(:);
minWidth = max(resolution * 2, span / 400);

for k = 1:numPeaks
    [peakValue, idx] = max(residual);
    if ~isfinite(peakValue) || peakValue <= 0
        break;
    end

    [leftIdx, rightIdx] = localValleyBounds(residual, idx);
    width = localHalfWidth(x, residual, idx, leftIdx, rightIdx, minWidth);
    if ~isfinite(width) || width <= 0
        width = minWidth;
    end

    centers(k) = x(idx);
    widths(k) = width;
    found = found + 1;

    shape = localShape(x, centers(k), widths(k), 'gaussian');
    residual = residual - shape * peakValue;
end

if found > 0
    centers = centers(1:found);
    widths = widths(1:found);
end
end

function [leftIdx, rightIdx] = localValleyBounds(y, peakIdx)
n = numel(y);
leftIdx = peakIdx;
while leftIdx > 1 && y(leftIdx - 1) < y(leftIdx)
    leftIdx = leftIdx - 1;
end

rightIdx = peakIdx;
while rightIdx < n && y(rightIdx + 1) < y(rightIdx)
    rightIdx = rightIdx + 1;
end
end

function width = localHalfWidth(x, y, peakIdx, leftIdx, rightIdx, minWidth)
half = y(peakIdx) / 2;
n = numel(y);

l = peakIdx;
while l > leftIdx && l > 1 && y(l) > half
    l = l - 1;
end

r = peakIdx;
while r < rightIdx && r < n && y(r) > half
    r = r + 1;
end

if l < peakIdx && r > peakIdx && y(l) <= half && y(r) <= half
    xLeft = localCross(x(l), y(l), x(l + 1), y(l + 1), half);
    xRight = localCross(x(r - 1), y(r - 1), x(r), y(r), half);
    width = xRight - xLeft;
else
    width = x(min(r, n)) - x(max(l, 1));
end

if ~isfinite(width) || width < minWidth
    width = minWidth;
end
end

function v = localCross(x1, y1, x2, y2, target)
if y2 == y1
    v = (x1 + x2) / 2;
else
    v = x1 + (target - y1) * (x2 - x1) / (y2 - y1);
end
end

function factor = localAreaFactor(model)
switch lower(model)
    case 'lorentzian'
        factor = pi / 2;
    otherwise
        factor = sqrt(pi / (4 * log(2)));
end
end

function y = localEvaluate(peaks, baseline, x, model)
y = baseline * ones(size(x));
for k = 1:numel(peaks)
    y = y + localShape(x, peaks(k).center, peaks(k).fwhm, model) * peaks(k).amplitude;
end
end

function shape = localShape(x, center, width, model)
width = max(width, 1e-9);
switch lower(model)
    case 'lorentzian'
        gamma = width / 2;
        shape = 1 ./ (1 + ((x - center) / gamma) .^ 2);
    otherwise
        sigma = width / (2 * sqrt(2 * log(2)));
        shape = exp(-((x - center) .^ 2) / (2 * sigma ^ 2));
end
end

function q = localToUnit(value, lower, upper)
if upper <= lower
    q = 0;
    return;
end
t = (value - lower) / (upper - lower);
t = min(max(t, 1e-4), 1 - 1e-4);
q = log(t / (1 - t));
end

function q = localToLogUnit(value, lower, upper)
if upper <= lower
    q = 0;
    return;
end
t = (log(max(value, lower)) - log(lower)) / (log(upper) - log(lower));
t = min(max(t, 1e-4), 1 - 1e-4);
q = log(t / (1 - t));
end

function v = localFromUnit(q, lower, upper)
v = lower + (upper - lower) / (1 + exp(-q));
end

function v = localFromLogUnit(q, lower, upper)
t = 1 / (1 + exp(-q));
v = exp(log(lower) + t * (log(upper) - log(lower)));
end

function [residual, centers, widths, amplitudes, baseline] = localResidual(q, x, y, ...
        model, numPeaks, minCenter, maxCenter, minWidth, maxWidth)

centers = zeros(numPeaks, 1);
widths = zeros(numPeaks, 1);
for k = 1:numPeaks
    centers(k) = localFromUnit(q(2 * k - 1), minCenter, maxCenter);
    widths(k) = localFromLogUnit(q(2 * k), minWidth, maxWidth);
end

design = ones(numel(x), numPeaks + 1);
for k = 1:numPeaks
    design(:, k) = localShape(x, centers(k), widths(k), model);
end

coef = design \ y;
amplitudes = coef(1:numPeaks);
baseline = coef(end);

predicted = design * coef;
residual = sum((y - predicted) .^ 2);

penalty = sum(abs(min(0, amplitudes))) + abs(min(0, baseline));
if penalty > 0
    residual = residual + 1e12 * penalty;
end
end
