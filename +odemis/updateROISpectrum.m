function updateROISpectrum(fig, rowStart, rowEnd, colStart, colEnd)
appData = guidata(fig);

activeSim = odemis.activeData(appData);
if ~isfield(activeSim, 'totalSpectra') || isempty(activeSim.totalSpectra)
    return;
end

totalSpectra = 0;
count = 0;

for i = rowStart:rowEnd
    for j = colStart:colEnd
        spectrum = activeSim.totalSpectra{i, j};
        if ~isempty(spectrum)
            totalSpectra = totalSpectra + spectrum(:, 2);
            count = count + 1;
        end
    end
end

if count < 1
    return;
end

avgSpectrum = totalSpectra / count;
wavelength = activeSim.totalSpectra{rowStart, colStart}(:, 1);

smoothWindow = odemis.fieldOrDefault(appData, 'roiSmoothWindow', 1);
denoiseMode = odemis.fieldOrDefault(appData, 'denoiseMode', 'off');

if ~isempty(smoothWindow) && smoothWindow > 1
    avgSpectrum = odemis.smoothSpectrum(double(avgSpectrum), smoothWindow);
else
    avgSpectrum = double(avgSpectrum);
end

cla(appData.ax4);
plot(appData.ax4, wavelength, avgSpectrum, 'LineWidth', 2, 'DisplayName', 'ROI mean');
appData.ax4.UserData = struct('wavelengths', wavelength, 'intensities', avgSpectrum);

suffix = '';
if ~isempty(smoothWindow) && smoothWindow > 1
    suffix = sprintf('%s | smoothed %d pt', suffix, smoothWindow);
end
if ~strcmp(denoiseMode, 'off')
    suffix = sprintf('%s | denoised', suffix);
end

title(appData.ax4, sprintf('ROI Average Spectrum%s', suffix));
xlabel(appData.ax4, 'Wavelength (nm)');
ylabel(appData.ax4, 'Intensity');
grid(appData.ax4, 'on');
odemis.fitSpectrumIfEnabled(fig, appData.ax4, 'roi');
end
