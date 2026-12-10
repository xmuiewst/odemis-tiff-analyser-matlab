function calculatePeakWavelength(fig)
appData = guidata(fig);

if ~isfield(appData, 'roiPoints') || size(appData.roiPoints, 1) ~= 2
    uialert(fig, 'Please select an ROI first', 'No ROI Selected');
    return;
end

point1 = appData.roiPoints(1, :);
point2 = appData.roiPoints(2, :);
rowStart = min(point1(1), point2(1));
rowEnd = max(point1(1), point2(1));
colStart = min(point1(2), point2(2));
colEnd = max(point1(2), point2(2));

roiRows = rowEnd - rowStart + 1;
roiCols = colEnd - colStart + 1;

if ~isfield(appData.simulationData, 'totalSpectra') || isempty(appData.simulationData.totalSpectra)
    uialert(fig, 'No spectral data available', 'Data Error');
    return;
end

peakWlMap = zeros(roiRows, roiCols);

hWaitbar = waitbar(0, 'Calculating peak wavelength for each pixel...');

for i = 1:roiRows
    for j = 1:roiCols
        orig_i = rowStart + i - 1;
        orig_j = colStart + j - 1;

        spectrum = appData.simulationData.totalSpectra{orig_i, orig_j};

        if ~isempty(spectrum)
            [maxIntensity, maxIdx] = max(spectrum(:, 2));

            if maxIntensity > 0
                peakWlMap(i, j) = spectrum(maxIdx, 1);
            else
                peakWlMap(i, j) = 0;
            end
        else
            peakWlMap(i, j) = 0;
        end
    end
    waitbar(i / roiRows, hWaitbar);
end
close(hWaitbar);

allInVisibleRange = true;
visibleRange = [380, 780];
cla(appData.ax3);

if allInVisibleRange
    imagesc(appData.ax3, peakWlMap);
    visibleColormap = odemis.createVisibleLightColormap();
    colormap(appData.ax3, visibleColormap);
    clim(appData.ax3, visibleRange);

    title(appData.ax3, 'Peak Wavelength Mapping - Visible Light Colors (nm)');
    cbar = colorbar(appData.ax3);
    set(cbar, 'Ticks', [400, 450, 500, 550, 600, 650, 700, 750]);
end

axis(appData.ax3, 'image');

appData.currentROIMapType = 'peak_wl';
appData.currentROIMapData = peakWlMap;
guidata(fig, appData);

img3 = findobj(appData.ax3, 'Type', 'image');
if ~isempty(img3)
    set(img3, 'ButtonDownFcn', @(src, event) odemis.selectPixelROI(src, event, fig));
end
end
