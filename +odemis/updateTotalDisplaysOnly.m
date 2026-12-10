function updateTotalDisplaysOnly(fig)
appData = guidata(fig);
if isempty(appData) || ~isfield(appData, 'simulationData') || isempty(appData.simulationData)
    return;
end

minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
if isempty(minSlider) || isempty(maxSlider)
    wavelengthRange = [400, 600];
else
    wavelengthRange = [minSlider.Value, maxSlider.Value];
end
data = appData.simulationData;

ax1 = appData.ax1;
cla(ax1);

if isfield(data, 'totalSpectra') && ~isempty(data.totalSpectra)
    [rows, cols] = size(data.totalSpectra);
    bandIntensityMap = zeros(rows, cols);

    allIntensities = [];
    for i = 1:rows
        for j = 1:cols
            spectrum = data.totalSpectra{i, j};
            if ~isempty(spectrum)
                inBand = spectrum(:, 1) >= wavelengthRange(1) & ...
                    spectrum(:, 1) <= wavelengthRange(2);
                bandIntensity = sum(spectrum(inBand, 2));
                bandIntensityMap(i, j) = bandIntensity;
                allIntensities = [allIntensities; bandIntensity];
            end
        end
    end

    lowerPrc = prctile(allIntensities, 2);
    upperPrc = prctile(allIntensities, 90);
    displayMap = min(max(bandIntensityMap, lowerPrc), upperPrc);

    img1 = imagesc(ax1, displayMap);
    title(ax1, sprintf('Secondary Electrons (%d-%d nm)', ...
        round(wavelengthRange(1)), round(wavelengthRange(2))));
else
    title(ax1, 'No Mapping Data');
    img1 = [];
end

if ~isempty(img1)
    img1.Tag = 'totalImage';
    img1.ButtonDownFcn = @(src, event) odemis.selectPixel(src, event, 'total');
    colorbar(ax1);
    axis(ax1, 'image');

    i_total = appData.selectedPixelTotal(1);
    j_total = appData.selectedPixelTotal(2);
    hold(ax1, 'on');
    rectangle(ax1, 'Position', [j_total - 0.5, i_total - 0.5, 1, 1], ...
        'EdgeColor', 'r', 'LineWidth', 2);
    if size(appData.roiPoints, 1) == 2
        point1 = appData.roiPoints(1, :);
        point2 = appData.roiPoints(2, :);
        rowStart = min(point1(1), point2(1));
        rowEnd = max(point1(1), point2(1));
        colStart = min(point1(2), point2(2));
        colEnd = max(point1(2), point2(2));

        rectangle(ax1, 'Position', ...
            [colStart - 0.5, rowStart - 0.5, colEnd - colStart + 1, rowEnd - rowStart + 1], ...
            'EdgeColor', 'r', 'LineWidth', 2);
    end
    hold(ax1, 'off');
end

ax2 = appData.ax2;
cla(ax2);
hold(ax2, 'on');
i_total = appData.selectedPixelTotal(1);
j_total = appData.selectedPixelTotal(2);

if ~isempty(data.totalSpectra) && i_total <= size(data.totalSpectra, 1) && ...
        j_total <= size(data.totalSpectra, 2)
    spectrum = data.totalSpectra{i_total, j_total};
    if ~isempty(spectrum) && size(spectrum, 2) >= 2
        plot(ax2, spectrum(:, 1), spectrum(:, 2), 'LineWidth', 2, 'DisplayName', 'Simulation');
    else
        title(ax2, 'Total Spectrum (No Data)');
    end
else
    title(ax2, 'Total Spectrum (No Data)');
end

if isfield(appData, 'importedSpectrum') && ~isempty(appData.importedSpectrum)
    imported = appData.importedSpectrum;
    if size(imported, 2) >= 2
        plot(ax2, imported(:, 1), imported(:, 2), '--', 'LineWidth', 2, ...
            'DisplayName', ['Imported: ' appData.importedSpectrumFile]);
    end
end
hold(ax2, 'off');
title(ax2, 'Total Spectrum');
xlabel(ax2, 'Wavelength (nm)');
ylabel(ax2, 'Intensity');
grid(ax2, 'on');
if ~isempty(legend(ax2))
    legend(ax2, 'show', 'Location', 'best');
end
end
