function fit = nonlinearSpectrumFit(wavelengths, intensities, model)
fit = struct('center', NaN, 'fwhm', NaN, 'amplitude', NaN, 'baseline', 0, ...
    'rsquare', NaN, 'model', model, 'valid', false);

wavelengths = double(wavelengths(:));
intensities = double(intensities(:));

n = numel(wavelengths);
if n < 8 || numel(intensities) ~= n
    return;
end

span = max(wavelengths) - min(wavelengths);
if ~isfinite(span) || span <= 0
    return;
end

baseline0 = odemis.estimateBaseline(intensities);
signal = intensities - baseline0;
[peakValue, peakIdx] = max(signal);
if ~isfinite(peakValue) || peakValue <= 0
    return;
end

center0 = wavelengths(peakIdx);
aboveHalf = signal > peakValue / 2;
width0 = 0;
if any(aboveHalf)
    halfWavelengths = wavelengths(aboveHalf);
    width0 = halfWavelengths(end) - halfWavelengths(1);
end
if ~isfinite(width0) || width0 <= 0
    width0 = span / 10;
end

resolution = median(diff(wavelengths));
if ~isfinite(resolution) || resolution <= 0
    resolution = span / max(1, n - 1);
end

minWidth = max(resolution, span / 500);
maxWidth = span;
minCenter = min(wavelengths);
maxCenter = max(wavelengths);

q0 = [toUnit(center0, minCenter, maxCenter), toLogUnit(width0, minWidth, maxWidth)];

objective = @(q) residualForShape(q, wavelengths, intensities, model, ...
    minCenter, maxCenter, minWidth, maxWidth);

options = optimset('Display', 'off', 'MaxFunEvals', 200, 'MaxIter', 100, ...
    'TolFun', 1e-10, 'TolX', 1e-10);

try
    q = fminsearch(objective, q0, options);
catch
    return;
end

[residual, center, width, amplitude, baseline] = ...
    residualForShape(q, wavelengths, intensities, model, ...
    minCenter, maxCenter, minWidth, maxWidth);

if ~isfinite(residual) || ~isfinite(center) || ~isfinite(width)
    return;
end
if width >= maxWidth * 0.5 || amplitude <= 0
    return;
end

total = sum((intensities - mean(intensities)) .^ 2);
if total > 0
    rsquare = 1 - residual / total;
else
    rsquare = NaN;
end

minRsquare = 0.4;
if ~isfinite(rsquare) || rsquare < minRsquare
    return;
end

fit.center = center;
fit.fwhm = width;
fit.amplitude = amplitude;
fit.baseline = baseline;
fit.rsquare = rsquare;
fit.valid = true;
end

function q = toUnit(value, lower, upper)
if upper <= lower
    q = 0;
    return;
end
t = (value - lower) / (upper - lower);
t = min(max(t, 1e-4), 1 - 1e-4);
q = log(t / (1 - t));
end

function q = toLogUnit(value, lower, upper)
if upper <= lower
    q = 0;
    return;
end
t = (log(max(value, lower)) - log(lower)) / (log(upper) - log(lower));
t = min(max(t, 1e-4), 1 - 1e-4);
q = log(t / (1 - t));
end

function v = fromUnit(q, lower, upper)
v = lower + (upper - lower) / (1 + exp(-q));
end

function v = fromLogUnit(q, lower, upper)
t = 1 / (1 + exp(-q));
v = exp(log(lower) + t * (log(upper) - log(lower)));
end

function [residual, center, width, amplitude, baseline] = ...
        residualForShape(q, x, y, model, minCenter, maxCenter, minWidth, maxWidth)

center = fromUnit(q(1), minCenter, maxCenter);
width = fromLogUnit(q(2), minWidth, maxWidth);

shape = spectrumShape(x, center, width, model);
design = [shape, ones(size(shape))];

coef = design \ y;
amplitude = coef(1);
baseline = coef(2);

if ~isfinite(amplitude)
    amplitude = 0;
end

predicted = design * coef;
residual = sum((y - predicted) .^ 2);

if amplitude < 0 || baseline < 0
    residual = residual + 1e12 * (abs(min(0, amplitude)) + abs(min(0, baseline)));
end
end

function shape = spectrumShape(x, center, width, model)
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
