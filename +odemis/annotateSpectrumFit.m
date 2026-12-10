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

cla(ax);
hold(ax, 'on');

hOriginal = plot(ax, wavelengths, intensities, '-', ...
    'Color', [0.20, 0.45, 0.85], 'LineWidth', 1.8, ...
    'DisplayName', 'Measured');

hFit = plot(ax, wavelengths, fit.fitted, '--', ...
    'Color', [0.15, 0.15, 0.15], 'LineWidth', 1.4, ...
    'DisplayName', sprintf('Multi-peak fit (%d peaks, R^2=%.3f)', ...
    numel(fit.peaks), fit.rsquare));

componentColors = lines(max(numel(fit.peaks), 1));
baseline = fit.baseline;

for k = 1:numel(fit.peaks)
    sigma = fit.peaks(k).fwhm / (2 * sqrt(2 * log(2)));
    component = fit.peaks(k).amplitude * ...
        exp(-((wavelengths - fit.peaks(k).center) .^ 2) / (2 * sigma ^ 2)) + baseline;
    plot(ax, wavelengths, component, ':', 'LineWidth', 1.1, ...
        'Color', componentColors(k, :), ...
        'DisplayName', sprintf('Peak %d', k));
end

yTop = max(intensities);
yRange = yTop - min(intensities);
if yRange <= 0
    yRange = max(yTop, 1);
end

for k = 1:numel(fit.peaks)
    center = fit.peaks(k).center;
    peakHeight = fit.peaks(k).amplitude + baseline;

    plot(ax, [center, center], [min(intensities), peakHeight], ':', ...
        'Color', componentColors(k, :), 'LineWidth', 1.0, ...
        'HandleVisibility', 'off');

    label = sprintf('%.1f nm\nFWHM %.1f nm\nI=%.0f', ...
        center, fit.peaks(k).fwhm, peakHeight);

    text(ax, center, peakHeight + yRange * 0.06, label, ...
        'FontSize', 8, 'Color', componentColors(k, :), ...
        'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
        'BackgroundColor', [1, 1, 1, 0.75], 'Margin', 1.5, ...
        'HandleVisibility', 'off');
end

hold(ax, 'off');
grid(ax, 'on');
xlabel(ax, 'Wavelength (nm)');
ylabel(ax, 'Intensity');
xlim(ax, [min(wavelengths), max(wavelengths)]);
ylim(ax, [min(intensities) - yRange * 0.05, yTop + yRange * 0.35]);

title(ax, sprintf('Multi-peak fit: %d components, R^2 = %.4f', ...
    numel(fit.peaks), fit.rsquare));

legend(ax, 'Location', 'northeast', 'FontSize', 7);

ax.UserData = struct('wavelengths', wavelengths, 'intensities', intensities, ...
    'fit', fit, 'fitted', true);

ok = true;
end