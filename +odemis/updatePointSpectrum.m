function updatePointSpectrum(fig, appData)
if nargin < 2 || isempty(appData)
    appData = guidata(fig);
end

data = odemis.activeData(appData);
if ~isfield(data, 'totalSpectra') || isempty(data.totalSpectra)
    return;
end

i_total = appData.selectedPixelTotal(1);
j_total = appData.selectedPixelTotal(2);

smoothWindow = odemis.fieldOrDefault(appData, 'roiSmoothWindow', 1);
denoiseMode = odemis.fieldOrDefault(appData, 'denoiseMode', 'off');
isProcessed = (~isempty(smoothWindow) && smoothWindow > 1) || ~strcmp(denoiseMode, 'off');

ax2 = appData.ax2;
cla(ax2);
hold(ax2, 'on');
plotted = false;

if i_total <= size(data.totalSpectra, 1) && j_total <= size(data.totalSpectra, 2)
    spectrum = data.totalSpectra{i_total, j_total};
    if ~isempty(spectrum) && size(spectrum, 2) >= 2
        wavelengths = spectrum(:, 1);
        intensities = double(spectrum(:, 2));

        if isProcessed && isfield(appData, 'simulationData') && ...
                isfield(appData.simulationData, 'totalSpectra')
            rawSpectrum = appData.simulationData.totalSpectra{i_total, j_total};
            if ~isempty(rawSpectrum) && size(rawSpectrum, 2) >= 2
                plot(ax2, rawSpectrum(:, 1), double(rawSpectrum(:, 2)), ':', ...
                    'Color', [0.55, 0.55, 0.55], 'LineWidth', 1.2, ...
                    'DisplayName', 'Raw (before processing)');
            end
        end

        if ~isempty(smoothWindow) && smoothWindow > 1
            intensities = odemis.smoothSpectrum(intensities, smoothWindow);
        end

        plot(ax2, wavelengths, intensities, 'LineWidth', 2, 'DisplayName', 'Processed');
        ax2.UserData = struct('wavelengths', wavelengths, 'intensities', intensities);
        plotted = true;
    end
end

if isfield(appData, 'importedSpectrum') && ~isempty(appData.importedSpectrum)
    imported = appData.importedSpectrum;
    if size(imported, 2) >= 2
        plot(ax2, imported(:, 1), imported(:, 2), '--', 'LineWidth', 2, ...
            'DisplayName', ['Imported: ' appData.importedSpectrumFile]);
    end
end

hold(ax2, 'off');

suffix = '';
if ~isempty(smoothWindow) && smoothWindow > 1
    suffix = sprintf('%s | smoothed %d pt', suffix, smoothWindow);
end
if ~strcmp(denoiseMode, 'off')
    suffix = sprintf('%s | denoised', suffix);
end

if plotted
    title(ax2, sprintf('Spectrum at pixel [%d, %d]%s', i_total, j_total, suffix));
else
    title(ax2, 'Spectrum (No Data)');
end
xlabel(ax2, 'Wavelength (nm)');
ylabel(ax2, 'Intensity');
grid(ax2, 'on');
legend(ax2, 'show', 'Location', 'best');
if isfield(data, 'wavelengths') && ~isempty(data.wavelengths)
    xlim(ax2, [min(data.wavelengths), max(data.wavelengths)]);
end

if plotted
    odemis.fitSpectrumIfEnabled(fig, ax2, 'total');
end
end
