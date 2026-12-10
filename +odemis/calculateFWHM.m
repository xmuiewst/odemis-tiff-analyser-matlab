function calculateFWHM(fig)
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

fwhmMap = zeros(roiRows, roiCols);

hWaitbar = waitbar(0, 'Calculating FWHM for each pixel...');

for i = 1:roiRows
    for j = 1:roiCols
        orig_i = rowStart + i - 1;
        orig_j = colStart + j - 1;

        spectrum = appData.simulationData.totalSpectra{orig_i, orig_j};

        if ~isempty(spectrum)

            [maxIntensity, maxIdx] = max(spectrum(:, 2));

            if maxIntensity > 0
                halfMax = maxIntensity / 2;

                leftIdx = maxIdx;
                while leftIdx > 1 && spectrum(leftIdx, 2) > halfMax
                    leftIdx = leftIdx - 1;
                end

                rightIdx = maxIdx;
                while rightIdx < size(spectrum, 1) && spectrum(rightIdx, 2) > halfMax
                    rightIdx = rightIdx + 1;
                end

                if leftIdx > 1 && rightIdx < size(spectrum, 1)

                    x_left = [spectrum(leftIdx, 1), spectrum(leftIdx + 1, 1)];
                    y_left = [spectrum(leftIdx, 2), spectrum(leftIdx + 1, 2)];
                    leftWL = interp1(y_left, x_left, halfMax);

                    x_right = [spectrum(rightIdx - 1, 1), spectrum(rightIdx, 1)];
                    y_right = [spectrum(rightIdx - 1, 2), spectrum(rightIdx, 2)];
                    rightWL = interp1(y_right, x_right, halfMax);

                    fwhm = rightWL - leftWL;
                else
                    fwhm = spectrum(rightIdx, 1) - spectrum(leftIdx, 1);
                end

                fwhmMap(i, j) = fwhm;
            else
                fwhmMap(i, j) = 0;
            end
        else
            fwhmMap(i, j) = 0;
        end
    end
    waitbar(i / roiRows, hWaitbar);
end
close(hWaitbar);

cla(appData.ax3);
imagesc(appData.ax3, fwhmMap);
colormap(appData.ax3, 'parula');
clim(appData.ax3, 'auto');

title(appData.ax3, 'FWHM Mapping (nm)');
colorbar(appData.ax3);
axis(appData.ax3, 'image');

appData.currentROIMapType = 'fwhm';
appData.currentROIMapData = fwhmMap;
guidata(fig, appData);

img3 = findobj(appData.ax3, 'Type', 'image');
if ~isempty(img3)
    set(img3, 'ButtonDownFcn', @(src, event) odemis.selectPixelROI(src, event, fig));
end
end
