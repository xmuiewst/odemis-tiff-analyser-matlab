function processROI(fig)
appData = guidata(fig);

if ~isfield(appData, 'roiPoints') || size(appData.roiPoints, 1) ~= 2
    return;
end

point1 = appData.roiPoints(1, :);
point2 = appData.roiPoints(2, :);

rowStart = min(point1(1), point2(1));
rowEnd = max(point1(1), point2(1));
colStart = min(point1(2), point2(2));
colEnd = max(point1(2), point2(2));

activeSim = odemis.activeData(appData);

if isfield(activeSim, 'totalSpectra') && ~isempty(activeSim.totalSpectra)
    wavelengthRange = odemis.currentBand(fig, appData);

    roiRows = rowEnd - rowStart + 1;
    roiCols = colEnd - colStart + 1;
    bandIntensityMap = zeros(roiRows, roiCols);

    for i = 1:roiRows
        for j = 1:roiCols
            orig_i = rowStart + i - 1;
            orig_j = colStart + j - 1;
            spectrum = activeSim.totalSpectra{orig_i, orig_j};
            if ~isempty(spectrum)
                inBand = spectrum(:, 1) >= wavelengthRange(1) & ...
                    spectrum(:, 1) <= wavelengthRange(2);
                bandIntensityMap(i, j) = sum(spectrum(inBand, 2));
            end
        end
    end

    appData.originalROIMap = bandIntensityMap;
    appData.originalROIBand = wavelengthRange;
    guidata(fig, appData);
end

odemis.renderRoiMap(fig, guidata(fig));
odemis.updateROISpectrum(fig, rowStart, rowEnd, colStart, colEnd);
end
