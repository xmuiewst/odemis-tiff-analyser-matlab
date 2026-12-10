function calculatePeakIntensity(fig)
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

peakIntensityMap = zeros(roiRows, roiCols);

hWaitbar = waitbar(0, 'Calculating peak intensity for each pixel...');

for i = 1:roiRows
    for j = 1:roiCols
        orig_i = rowStart + i - 1;
        orig_j = colStart + j - 1;

        spectrum = appData.simulationData.totalSpectra{orig_i, orig_j};

        if ~isempty(spectrum)
            [maxIntensity, ~] = max(spectrum(:, 2));
            peakIntensityMap(i, j) = maxIntensity;
        else
            peakIntensityMap(i, j) = 0;
        end
    end
    waitbar(i / roiRows, hWaitbar);
end
close(hWaitbar);

cla(appData.ax3);
imagesc(appData.ax3, peakIntensityMap);
colormap(appData.ax3, 'parula');
clim(appData.ax3, 'auto');

title(appData.ax3, 'Peak Intensity Mapping');
colorbar(appData.ax3);
axis(appData.ax3, 'image');

appData.currentROIMapType = 'peak_intensity';
appData.currentROIMapData = peakIntensityMap;
guidata(fig, appData);

img3 = findobj(appData.ax3, 'Type', 'image');
if ~isempty(img3)
    set(img3, 'ButtonDownFcn', @(src, event) odemis.selectPixelROI(src, event, fig));
end
end
