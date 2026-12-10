function exportAnalysisReport(fig)
appData = guidata(fig);

if isempty(appData.simulationData) || ~isfield(appData.simulationData, 'spectralCube')
    uialert(fig, 'Import a TIFF file first', 'No Data');
    return;
end

[filename, pathname] = uiputfile({'*.xlsx', 'Excel Workbook (*.xlsx)'}, ...
    'Export analysis report', 'odemis_analysis.xlsx');
if isequal(filename, 0) || isequal(pathname, 0)
    return;
end

fullpath = fullfile(pathname, filename);
if ~endsWith(lower(fullpath), '.xlsx')
    fullpath = [fullpath '.xlsx'];
end

hWait = uiprogressdlg(fig, 'Title', 'Exporting', ...
    'Message', 'Building analysis workbook...', 'Indeterminate', 'on');
drawnow;

try
    data = appData.simulationData;

    summaryRows = {};
    summaryRows(end + 1, :) = {'Property', 'Value'};
    summaryRows(end + 1, :) = {'Source file', data.fullpath};
    summaryRows(end + 1, :) = {'Spectral rows', data.spectralRows};
    summaryRows(end + 1, :) = {'Spectral columns', data.spectralCols};
    summaryRows(end + 1, :) = {'Wavelength bins', numel(data.wavelengths)};
    summaryRows(end + 1, :) = {'Wavelength min (nm)', min(data.wavelengths)};
    summaryRows(end + 1, :) = {'Wavelength max (nm)', max(data.wavelengths)};
    summaryRows(end + 1, :) = {'Total pages', numel(data.tiffInfo)};
    summaryRows(end + 1, :) = {'File size (bytes)', data.tiffInfo(1).FileSize};

    writecell(summaryRows, fullpath, 'Sheet', 'Summary');

    cube = double(data.spectralCube);
    valid = true(size(data.wavelengths));
    meanSpectrum = mean(reshape(cube, [], numel(data.wavelengths)), 1)';
    spectrumTable = table(data.wavelengths, meanSpectrum, 'VariableNames', ...
        {'Wavelength_nm', 'MeanIntensity'});
    writetable(spectrumTable, fullpath, 'Sheet', 'GlobalMeanSpectrum');

    if isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2
        stats = odemis.computeRoiStats(appData);
        roiTable = table(stats.wavelengths, stats.meanSpectrum, stats.medianSpectrum, ...
            stats.stdSpectrum, stats.totalSpectrum, 'VariableNames', ...
            {'Wavelength_nm', 'MeanIntensity', 'MedianIntensity', 'StdIntensity', 'TotalIntensity'});
        writetable(roiTable, fullpath, 'Sheet', 'ROIAverageSpectrum');

        metricRows = {
            'Peak wavelength (nm)', stats.peakWavelength
            'Peak intensity (counts)', stats.peakIntensity
            'Centroid (nm)', stats.centroid
            'FWHM half-max (nm)', stats.fwhm
            'Gaussian FWHM (nm)', stats.gaussianFit.fwhm
            'Gaussian center (nm)', stats.gaussianFit.center
            'Gaussian R^2', stats.gaussianFit.rsquare
            'Lorentzian FWHM (nm)', stats.lorentzianFit.fwhm
            'Lorentzian center (nm)', stats.lorentzianFit.center
            'Lorentzian R^2', stats.lorentzianFit.rsquare
            'ROI pixel count', stats.pixelCount
            };
        writecell([{'Metric', 'Value'}; metricRows], fullpath, 'Sheet', 'ROIMetrics');

        if ~isempty(stats.peaks)
            peakCells = cell(numel(stats.peaks), 3);
            for k = 1:numel(stats.peaks)
                peakCells{k, 1} = stats.peaks(k).wavelength;
                peakCells{k, 2} = stats.peaks(k).intensity;
                peakCells{k, 3} = stats.peaks(k).index;
            end
            writecell([{'PeakWavelength_nm', 'Intensity', 'Index'}; peakCells], ...
                fullpath, 'Sheet', 'DetectedPeaks');
        end
    end

    if isfield(appData, 'lineScanData') && ~isempty(appData.lineScanData)
        profile = appData.lineScanData;
        lineTable = table(profile.distance_nm, profile.intensity, ...
            profile.peakWavelength, profile.centroid, profile.fwhm, ...
            'VariableNames', {'Distance_nm', 'Intensity', 'PeakWavelength_nm', ...
            'Centroid_nm', 'FWHM_nm'});
        writetable(lineTable, fullpath, 'Sheet', 'LineScan');
    end

    if isfield(appData, 'currentROIMapData') && ~isempty(appData.currentROIMapData)
        map = appData.currentROIMapData;
        writecell({'MappingMode', appData.currentROIMapType}, fullpath, 'Sheet', 'Mapping');
        writematrix(map, fullpath, 'Sheet', 'Mapping', 'Range', 'A2');
    end

    close(hWait);
    msgbox(sprintf('Analysis report written to:\n%s', fullpath), 'Export Complete');

catch ME
    close(hWait);
    errordlg(sprintf('Export failed: %s', ME.message), 'Export Error');
end
end
