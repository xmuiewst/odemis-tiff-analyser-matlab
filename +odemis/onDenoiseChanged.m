function onDenoiseChanged(fig, mode)
appData = guidata(fig);

if strcmp(mode, 'off')
    appData.denoisedData = [];
    appData.denoiseMode = 'off';
    guidata(fig, appData);
    odemis.updateDisplays(fig);
    return;
end

if isempty(appData.simulationData) || ~isfield(appData.simulationData, 'spectralCube')
    uialert(fig, 'Import a TIFF file first', 'No Data');
    return;
end

hWait = uiprogressdlg(fig, 'Title', 'Denoising', ...
    'Message', sprintf('Applying %s...', mode), 'Indeterminate', 'on');
drawnow;

try
    data = appData.simulationData;

    switch mode
        case {'sg11', 'sg21'}
            if strcmp(mode, 'sg11')
                windowLength = 11;
            else
                windowLength = 21;
            end
            [rows, cols, numWavelengths] = size(data.spectralCube);
            denoisedCube = zeros(rows, cols, numWavelengths, 'like', data.spectralCube);
            for i = 1:rows
                for j = 1:cols
                    denoisedCube(i, j, :) = uint16(odemis.savitzkyGolay( ...
                        double(squeeze(data.spectralCube(i, j, :))), windowLength, 3));
                end
            end
            label = sprintf('Savitzky-Golay %d pt', windowLength);

        otherwise
            components = 8;
            if strcmp(mode, 'pca4')
                components = 4;
            elseif strcmp(mode, 'pca16')
                components = 16;
            end
            [denoisedCube, info] = odemis.pcaDenoiseCube(data.spectralCube, components);
            label = sprintf('PCA %d comp (%.2f%% var)', components, 100 * sum(info.explainedVariance));
    end

    denoisedData = data;
    denoisedData.spectralCube = denoisedCube;
    denoisedData.spectra = odemis.cubeToSpectra(denoisedCube, data.wavelengths);
    denoisedData.totalIntensityMap = sum(denoisedCube, 3);

    delta = abs(double(denoisedCube) - double(data.spectralCube));
    maxDelta = max(delta(:));
    meanDelta = mean(delta(:));
    changedFraction = 100 * mean(delta(:) > 0);

    appData.denoisedData = denoisedData;
    appData.denoiseMode = mode;
    appData.denoiseLabel = label;
    appData.denoiseStats = struct('maxDelta', maxDelta, ...
        'meanDelta', meanDelta, 'changedPct', changedFraction);
    guidata(fig, appData);

    close(hWait);
    odemis.updateDisplays(fig);

    odemis.showTransientStatus(fig, sprintf( ...
        'Denoise %s: mean change %.2f counts, max %d, %.1f%% of samples altered', ...
        label, meanDelta, round(maxDelta), changedFraction));

catch ME
    close(hWait);
    uialert(fig, sprintf('Denoise failed: %s', ME.message), 'Denoise Error');
end
end
