function processROI(fig)
appData = guidata(fig);

activeSim = odemis.activeData(appData);

if ~isfield(activeSim, 'spectralCube') || isempty(activeSim.spectralCube)
    return;
end

cubeRows = size(activeSim.spectralCube, 1);
cubeCols = size(activeSim.spectralCube, 2);

b = odemis.clampedRoiBounds(appData, cubeRows, cubeCols);

if ~b.valid
    cla(appData.ax3);
    title(appData.ax3, 'ROI outside image - please reselect');
    axis(appData.ax3, 'image');
    colorbar(appData.ax3, 'off');
    cla(appData.ax4);
    title(appData.ax4, 'ROI Spectrum');
    appData.ax4.UserData = [];
    guidata(fig, appData);
    return;
end

rowStart = b.rowStart;
rowEnd = b.rowEnd;
colStart = b.colStart;
colEnd = b.colEnd;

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
