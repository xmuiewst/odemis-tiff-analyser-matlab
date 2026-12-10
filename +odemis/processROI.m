function processROI(fig)
appData = guidata(fig);
point1 = appData.roiPoints(1, :);
point2 = appData.roiPoints(2, :);

rowStart = min(point1(1), point2(1));
rowEnd = max(point1(1), point2(1));
colStart = min(point1(2), point2(2));
colEnd = max(point1(2), point2(2));

if isfield(appData.simulationData, 'totalSpectra') && ~isempty(appData.simulationData.totalSpectra)
    minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
    maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
    if isempty(minSlider) || isempty(maxSlider)
        wavelengthRange = [400, 600];
    else
        wavelengthRange = [minSlider.Value, maxSlider.Value];
    end

    roiRows = rowEnd - rowStart + 1;
    roiCols = colEnd - colStart + 1;
    bandIntensityMap = zeros(roiRows, roiCols);

    allIntensities = [];
    for i = 1:roiRows
        for j = 1:roiCols
            orig_i = rowStart + i - 1;
            orig_j = colStart + j - 1;
            spectrum = appData.simulationData.totalSpectra{orig_i, orig_j};
            if ~isempty(spectrum)
                inBand = spectrum(:, 1) >= wavelengthRange(1) & ...
                    spectrum(:, 1) <= wavelengthRange(2);
                bandIntensity = sum(spectrum(inBand, 2));
                bandIntensityMap(i, j) = bandIntensity;
                allIntensities = [allIntensities; bandIntensity];
            end
        end
    end

    if ~isempty(allIntensities)
        lowerPrc = prctile(allIntensities, 2);
        upperPrc = prctile(allIntensities, 90);
        displayMap = min(max(bandIntensityMap, lowerPrc), upperPrc);
    else
        displayMap = bandIntensityMap;
    end

    appData.originalROIMap = displayMap;
    appData.currentROIMapType = 'intensity';
    guidata(fig, appData);

    cla(appData.ax3);
    imagesc(appData.ax3, displayMap);
    title(appData.ax3, sprintf('ROI Mapping (%d-%d nm)', ...
        round(wavelengthRange(1)), round(wavelengthRange(2))));
    colorbar(appData.ax3);
    axis(appData.ax3, 'image');

    img3 = findobj(appData.ax3, 'Type', 'image');
    if ~isempty(img3)
        set(img3, 'ButtonDownFcn', @(src, event) odemis.selectPixelROI(src, event, fig));
    end

    odemis.updateROISpectrum(fig, rowStart, rowEnd, colStart, colEnd);
end
end
