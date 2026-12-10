function updateDisplays(fig)
appData = guidata(fig);
if isempty(appData) || ~isfield(appData, 'simulationData') || isempty(appData.simulationData)
    return;
end

data = appData.simulationData;
isImportedTiff = isfield(data, 'isImportedTiff') && data.isImportedTiff;

minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
if isempty(minSlider) || isempty(maxSlider)
    wavelengthRange = [400, 600];
else
    wavelengthRange = [minSlider.Value, maxSlider.Value];
end

if isfield(data, 'spectralRows') && isfield(data, 'spectralCols')
    spectralRows = data.spectralRows;
    spectralCols = data.spectralCols;
else
    spectralRows = size(data.totalSpectra, 1);
    spectralCols = size(data.totalSpectra, 2);
end

appData.selectedPixelTotal(1) = min(max(1, appData.selectedPixelTotal(1)), spectralRows);
appData.selectedPixelTotal(2) = min(max(1, appData.selectedPixelTotal(2)), spectralCols);

guidata(fig, appData);

i_total = appData.selectedPixelTotal(1);
j_total = appData.selectedPixelTotal(2);

if isfield(appData, 'wavelengthSlider') && isvalid(appData.wavelengthSlider)
    wavelengthRange = appData.wavelengthSlider.Value;
else
    wavelengthRange = [400, 600];
end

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
end

ax2 = appData.ax2;
cla(ax2);
hold(ax2, 'on');
if ~isempty(data.totalSpectra) && i_total <= size(data.totalSpectra, 1) && ...
        j_total <= size(data.totalSpectra, 2)
    spectrum = data.totalSpectra{i_total, j_total};
    if ~isempty(spectrum) && size(spectrum, 2) >= 2
        plot(ax2, spectrum(:, 1), spectrum(:, 2), 'LineWidth', 2, 'DisplayName', 'Simulation');
        title(ax2, 'Total Spectrum');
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
legend(ax2, 'show', 'Location', 'best');

if size(appData.roiPoints, 1) == 2
    point1 = appData.roiPoints(1, :);
    point2 = appData.roiPoints(2, :);
    rowStart = min(point1(1), point2(1));
    rowEnd = max(point1(1), point2(1));
    colStart = min(point1(2), point2(2));
    colEnd = max(point1(2), point2(2));

    if exist('bandIntensityMap', 'var') && ~isempty(bandIntensityMap)
        roiMap = bandIntensityMap(rowStart:rowEnd, colStart:colEnd);

        roiDisplayMap = min(max(roiMap, lowerPrc), upperPrc);

        cla(appData.ax3);
        imagesc(appData.ax3, roiDisplayMap);
        title(appData.ax3, sprintf('ROI Mapping (%d-%d nm)', ...
            round(wavelengthRange(1)), round(wavelengthRange(2))));
        colorbar(appData.ax3);
        axis(appData.ax3, 'image');

        img3 = findobj(appData.ax3, 'Type', 'image');
        if ~isempty(img3)
            set(img3, 'ButtonDownFcn', @(src, event) odemis.selectPixelROI(src, event, fig));
        end

        odemis.updateROIMappingDisplay(fig);

        if ~isfield(appData, 'selectedPixelROI') || isempty(appData.selectedPixelROI)
            cla(appData.ax4);
            title(appData.ax4, 'ROI Spectrum - Click on ROI to view spectrum');
            xlabel(appData.ax4, 'Wavelength (nm)');
            ylabel(appData.ax4, 'Intensity');
            grid(appData.ax4, 'on');
        end
    end
else
    cla(appData.ax3);
    title(appData.ax3, 'ROI Mapping');
    cla(appData.ax4);
    title(appData.ax4, 'ROI Spectrum');
end
if isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2
    odemis.processROI(fig);
end
drawnow;
end
