function fit = fitGaussianPeak(wavelengths, intensities)
fit = struct('center', NaN, 'fwhm', NaN, 'amplitude', NaN, 'baseline', 0, 'valid', false);

wavelengths = wavelengths(:);
intensities = double(intensities(:));

n = numel(wavelengths);
if n < 5 || numel(intensities) ~= n
    return;
end

baseline = odemis.estimateBaseline(intensities);

for iteration = 1:4
    signal = intensities - baseline;
    peakValue = max(signal);
    if ~isfinite(peakValue) || peakValue <= 0
        return;
    end

    mask = signal > peakValue * 0.15;
    if sum(mask) < 4
        return;
    end

    x = wavelengths(mask);
    y = log(signal(mask));

    if numel(unique(x)) < 4
        return;
    end

    design = [x .^ 2, x, ones(numel(x), 1)];
    coef = design \ y;

    a = coef(1);
    b = coef(2);
    c = coef(3);

    if a >= 0
        return;
    end

    center = -b / (2 * a);
    sigma = sqrt(-1 / (2 * a));
    if ~isfinite(center) || ~isfinite(sigma) || sigma <= 0
        return;
    end

    amplitude = exp(c - b ^ 2 / (4 * a));
    model = amplitude * exp(-((wavelengths - center) .^ 2) / (2 * sigma ^ 2));

    tailMask = model < 0.05 * amplitude;
    if ~any(tailMask)
        break;
    end
    newBaseline = median(intensities(tailMask));
    if ~isfinite(newBaseline) || newBaseline < 0
        break;
    end
    if abs(newBaseline - baseline) < 1e-6 * max(1, abs(baseline))
        baseline = newBaseline;
        break;
    end
    baseline = newBaseline;
end

fit.center = center;
fit.fwhm = 2 * sqrt(2 * log(2)) * sigma;
fit.amplitude = amplitude;
fit.baseline = baseline;
fit.valid = true;
end
