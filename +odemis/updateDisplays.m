function updateDisplays(fig)
appData = guidata(fig);
if isempty(appData) || ~isfield(appData, 'simulationData') || isempty(appData.simulationData)
    return;
end

data = appData.simulationData;

if isfield(data, 'spectralRows') && isfield(data, 'spectralCols')
    spectralRows = data.spectralRows;
    spectralCols = data.spectralCols;
else
    spectralRows = size(data.totalSpectra, 1);
    spectralCols = size(data.totalSpectra, 2);
end

wavelengthRange = odemis.currentBand(fig, data);

appData.selectedPixelTotal(1) = min(max(1, appData.selectedPixelTotal(1)), spectralRows);
appData.selectedPixelTotal(2) = min(max(1, appData.selectedPixelTotal(2)), spectralCols);

displayMode = 'clband';
if isfield(appData, 'displayMode') && ~isempty(appData.displayMode)
    displayMode = appData.displayMode;
end

guidata(fig, appData);

i_total = appData.selectedPixelTotal(1);
j_total = appData.selectedPixelTotal(2);

ax1 = appData.ax1;
cla(ax1);

[displayMap, leftLabel] = odemis.renderLeftMap(data, displayMode, wavelengthRange);

isRgbMap = false;

if ~isempty(displayMap)
    [shown, isRgbMap] = odemis.prepareDisplayMap(displayMap, displayMode);
    if isRgbMap
        img1 = image(ax1, shown);
    else
        img1 = imagesc(ax1, shown);
        colormap(ax1, parula(256));
    end
    title(ax1, leftLabel);
else
    title(ax1, leftLabel);
    img1 = [];
end

if ~isempty(img1)
    img1.Tag = 'totalImage';
    img1.ButtonDownFcn = @(src, event) odemis.selectPixel(src, event, 'total');
    if ~isRgbMap
        colorbar(ax1);
    else
        colorbar(ax1, 'off');
    end
    axis(ax1, 'image');
end

ax2 = appData.ax2;
cla(ax2);
hold(ax2, 'on');
if ~isempty(data.totalSpectra) && i_total <= size(data.totalSpectra, 1) && ...
        j_total <= size(data.totalSpectra, 2)
    spectrum = data.totalSpectra{i_total, j_total};
    if ~isempty(spectrum) && size(spectrum, 2) >= 2
        plot(ax2, spectrum(:, 1), spectrum(:, 2), 'LineWidth', 2, 'DisplayName', 'Simulation');
        ax2.UserData = struct('wavelengths', spectrum(:, 1), 'intensities', spectrum(:, 2));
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
title(ax2, sprintf('Total Spectrum at pixel [%d, %d]', i_total, j_total));
xlabel(ax2, 'Wavelength (nm)');
ylabel(ax2, 'Intensity');
grid(ax2, 'on');
legend(ax2, 'show', 'Location', 'best');
xlim(ax2, [min(data.wavelengths), max(data.wavelengths)]);

if size(appData.roiPoints, 1) == 2
    odemis.processROI(fig);
else
    cla(appData.ax3);
    title(appData.ax3, 'ROI Mapping');
    cla(appData.ax4);
    title(appData.ax4, 'ROI Spectrum');
end

drawnow;
end
