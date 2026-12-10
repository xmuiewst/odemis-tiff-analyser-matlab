function fit = fitLorentzianPeak(wavelengths, intensities)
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
    y = 1 ./ signal(mask);

    if numel(unique(x)) < 4
        return;
    end

    design = [x .^ 2, x, ones(numel(x), 1)];
    coef = design \ y;

    a = coef(1);
    b = coef(2);
    c = coef(3);

    if a <= 0
        return;
    end

    center = -b / (2 * a);
    gammaSq = (c - b ^ 2 / (4 * a)) / a;
    if ~isfinite(center) || ~isfinite(gammaSq) || gammaSq <= 0
        return;
    end

    gamma = sqrt(gammaSq);
    amplitude = 1 / (a * gammaSq);
    model = amplitude ./ (1 + ((wavelengths - center) / gamma) .^ 2);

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
fit.fwhm = 2 * gamma;
fit.amplitude = amplitude;
fit.baseline = baseline;
fit.valid = true;
end
