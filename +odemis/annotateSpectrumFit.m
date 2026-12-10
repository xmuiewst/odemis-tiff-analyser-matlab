function ok = annotateSpectrumFit(ax, wavelengths, intensities, maxPeaks, quiet)
if nargin < 4 || isempty(maxPeaks)
    maxPeaks = 4;
end
if nargin < 5 || isempty(quiet)
    quiet = false;
end

ok = false;

wavelengths = double(wavelengths(:));
intensities = double(intensities(:));

if numel(wavelengths) ~= numel(intensities) || numel(wavelengths) < 8
    return;
end

fit = odemis.fitMultiPeakSpectrum(wavelengths, intensities, 'gaussian', maxPeaks);
if ~fit.valid
    if ~quiet
        uialert(ancestor(ax, 'figure'), ...
            'Could not fit this spectrum (too few points or no clear peaks).', 'Fit Failed');
    end
    return;
end

odemis.clearSpectrumDecorations(ax);
cla(ax);
hold(ax, 'on');

plot(ax, wavelengths, intensities, '-', ...
    'Color', [0.20, 0.45, 0.85], 'LineWidth', 1.8, ...
    'DisplayName', 'Measured');

plot(ax, wavelengths, fit.fitted, '--', ...
    'Color', [0.15, 0.15, 0.15], 'LineWidth', 1.4, ...
    'DisplayName', sprintf('fit (%d peak, R^2 %.3f)', numel(fit.peaks), fit.rsquare));

componentColors = lines(max(numel(fit.peaks), 1));
baseline = fit.baseline;

for k = 1:numel(fit.peaks)
    sigma = fit.peaks(k).fwhm / (2 * sqrt(2 * log(2)));
    component = fit.peaks(k).amplitude * ...
        exp(-((wavelengths - fit.peaks(k).center) .^ 2) / (2 * sigma ^ 2)) + baseline;
    plot(ax, wavelengths, component, ':', 'LineWidth', 1.1, ...
        'Color', componentColors(k, :), ...
        'DisplayName', sprintf('P%d %.0f nm', k, fit.peaks(k).center));
end

yTop = max(intensities);
yRange = yTop - min(intensities);
if yRange <= 0
    yRange = max(yTop, 1);
end

centers = [fit.peaks.center];
heights = [fit.peaks.amplitude] + baseline;
span = max(wavelengths) - min(wavelengths);

[~, order] = sort(centers);
levels = zeros(1, numel(order));
currentLevel = 0;
previousCenter = -Inf;

for idx = 1:numel(order)
    k = order(idx);
    if idx > 1 && (centers(k) - previousCenter) < span * 0.10
        currentLevel = mod(currentLevel + 1, 3);
    else
        currentLevel = 0;
    end
    levels(k) = currentLevel;
    previousCenter = centers(k);
end

textHandles = gobjects(0);
decorationHandles = gobjects(0);
highestLabel = yTop;

for k = 1:numel(fit.peaks)
    center = centers(k);
    peakHeight = heights(k);

    guide = plot(ax, [center, center], [min(intensities), peakHeight], ':', ...
        'Color', componentColors(k, :), 'LineWidth', 1.0, ...
        'HandleVisibility', 'off');
    decorationHandles(end + 1) = guide;

    yPos = peakHeight + yRange * (0.05 + 0.13 * levels(k));
    highestLabel = max(highestLabel, yPos + yRange * 0.22);

    label = sprintf('%.1f nm\nFWHM %.1f', center, fit.peaks(k).fwhm);

    th = text(ax, center, yPos, label, ...
        'FontSize', 7.5, 'Color', componentColors(k, :), ...
        'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
        'BackgroundColor', [1, 1, 1, 0.8], 'Margin', 1, ...
        'HandleVisibility', 'off');

    textHandles(end + 1) = th;
end

hold(ax, 'off');
grid(ax, 'on');
xlabel(ax, 'Wavelength (nm)');
ylabel(ax, 'Intensity');
xlim(ax, [min(wavelengths), max(wavelengths)]);
ylim(ax, [min(intensities) - yRange * 0.05, highestLabel]);

title(ax, sprintf('%d peaks, R^2 = %.4f', numel(fit.peaks), fit.rsquare));

legend(ax, 'Location', 'northeast', 'FontSize', 7);

ax.UserData = struct('wavelengths', wavelengths, 'intensities', intensities, ...
    'fit', fit, 'fitted', true, 'textHandles', textHandles, ...
    'decorationHandles', decorationHandles);

ok = true;
end