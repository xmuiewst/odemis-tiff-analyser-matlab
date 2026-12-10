function showRoiAverageSpectrum(fig)
appData = guidata(fig);

if ~isfield(appData, 'roiPoints') || size(appData.roiPoints, 1) ~= 2
    uialert(fig, 'Please select an ROI first', 'No ROI Selected');
    return;
end

stats = odemis.computeRoiStats(appData);
appData.roiStats = stats;
guidata(fig, appData);

mainFig = figure('Name', 'ROI Average Spectrum', 'NumberTitle', 'off', ...
    'Color', 'white', 'Position', [150, 150, 1000, 700]);

layout = uigridlayout(mainFig, [2, 1]);
layout.RowHeight = {'1x', 'fit'};
layout.Padding = [10, 10, 10, 10];

ax = uiaxes(layout);
ax.Layout.Row = 1;
hold(ax, 'on');

lowerBand = stats.meanSpectrum - stats.stdSpectrum;
upperBand = stats.meanSpectrum + stats.stdSpectrum;
fill(ax, [stats.wavelengths; flipud(stats.wavelengths)], ...
    [lowerBand; flipud(upperBand)], ...
    [0.85, 0.9, 1.0], 'EdgeColor', 'none', 'DisplayName', '+-1 sigma');
plot(ax, stats.wavelengths, stats.meanSpectrum, 'LineWidth', 2, ...
    'Color', [0, 0.3, 0.8], 'DisplayName', 'Mean');
plot(ax, stats.wavelengths, stats.medianSpectrum, '--', 'LineWidth', 1.5, ...
    'Color', [0.2, 0.6, 0.2], 'DisplayName', 'Median');

for k = 1:numel(stats.peaks)
    xline(ax, stats.peaks(k).wavelength, ':', 'Color', [0.6, 0.6, 0.6]);
end

if isfield(stats, 'multiPeakGaussian') && stats.multiPeakGaussian.valid
    mp = stats.multiPeakGaussian;
    plot(ax, stats.wavelengths, mp.fitted, '-', 'LineWidth', 2, ...
        'Color', [0.95, 0.45, 0.05], ...
        'DisplayName', sprintf('Multi-peak fit (%d peaks, R^2 %.4f)', ...
        numel(mp.peaks), mp.rsquare));
    colours = lines(max(numel(mp.peaks), 1));
    for k = 1:numel(mp.peaks)
        sigma = mp.peaks(k).fwhm / (2 * sqrt(2 * log(2)));
        component = mp.peaks(k).amplitude * ...
            exp(-((stats.wavelengths - mp.peaks(k).center) .^ 2) / (2 * sigma ^ 2)) + mp.baseline;
        plot(ax, stats.wavelengths, component, ':', 'LineWidth', 1.2, ...
            'Color', colours(k, :), ...
            'DisplayName', sprintf('%.1f nm (FWHM %.1f)', ...
            mp.peaks(k).center, mp.peaks(k).fwhm));
    end
elseif stats.gaussianFit.valid
    g = stats.gaussianFit;
    sigma = g.fwhm / (2 * sqrt(2 * log(2)));
    fitCurve = g.amplitude * exp(-((stats.wavelengths - g.center) .^ 2) / (2 * sigma ^ 2)) + g.baseline;
    plot(ax, stats.wavelengths, fitCurve, '-.', 'LineWidth', 1.5, ...
        'Color', [0.9, 0.4, 0], 'DisplayName', sprintf('Gaussian fit (FWHM %.1f nm)', g.fwhm));
end

hold(ax, 'off');
title(ax, sprintf('ROI Average Spectrum (%d pixels, rows %d-%d, cols %d-%d)', ...
    stats.pixelCount, stats.rowRange(1), stats.rowRange(2), ...
    stats.colRange(1), stats.colRange(2)));
xlabel(ax, 'Wavelength (nm)');
ylabel(ax, 'Mean intensity (counts)');
legend(ax, 'Location', 'best');
grid(ax, 'on');
xlim(ax, [min(stats.wavelengths), max(stats.wavelengths)]);

infoLayout = uigridlayout(layout, [1, 1]);
infoLayout.Layout.Row = 2;
infoLayout.RowHeight = {'fit'};

infoLines = {
    sprintf('Peak: %.2f nm at %.0f counts', stats.peakWavelength, stats.peakIntensity)
    sprintf('Centroid: %.2f nm', stats.centroid)
    sprintf('FWHM (half-max): %.2f nm', stats.fwhm)
    sprintf('Single Gaussian: FWHM %.2f nm, R^2 %.4f', stats.gaussianFit.fwhm, stats.gaussianFit.rsquare)
    };

if isfield(stats, 'multiPeakGaussian') && stats.multiPeakGaussian.valid
    mp = stats.multiPeakGaussian;
    infoLines{end + 1} = sprintf('Multi-peak: %d components, R^2 %.4f', numel(mp.peaks), mp.rsquare);
    for k = 1:numel(mp.peaks)
        infoLines{end + 1} = sprintf('   %.2f nm | FWHM %.2f nm | amp %.0f | area %.0f', ...
            mp.peaks(k).center, mp.peaks(k).fwhm, mp.peaks(k).amplitude, mp.peaks(k).area);
    end
end

infoLines{end + 1} = sprintf('Detected peaks: %d', numel(stats.peaks));

label = uitextarea(infoLayout, 'Editable', 'off', 'Value', infoLines, 'FontSize', 11);
label.Layout.Row = 1;
end
