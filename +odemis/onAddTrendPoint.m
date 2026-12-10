function onAddTrendPoint(panel, mainFig)
mainAppData = guidata(mainFig);

if ~isfield(mainAppData, 'roiPoints') || size(mainAppData.roiPoints, 1) ~= 2
    uialert(panel, 'Select an ROI on the main window first.', 'No ROI');
    return;
end

xEdit = findobj(panel, 'Tag', 'trendXField');
excitation = xEdit.Value;

stats = odemis.computeRoiStats(mainAppData);

peakNm = NaN;
fwhmNm = NaN;
source = '';

if stats.gaussianFit.valid
    peakNm = stats.gaussianFit.center;
    fwhmNm = stats.gaussianFit.fwhm;
    source = 'single Gaussian';
elseif isfield(stats, 'multiPeakGaussian') && stats.multiPeakGaussian.valid
    mp = stats.multiPeakGaussian;
    amps = [mp.peaks.amplitude];
    [~, dominant] = max(amps);
    peakNm = mp.peaks(dominant).center;
    fwhmNm = mp.peaks(dominant).fwhm;
    source = sprintf('multi-peak dominant (%d components)', numel(mp.peaks));
elseif isfinite(stats.peakWavelength)
    peakNm = stats.peakWavelength;
    fwhmNm = stats.fwhm;
    source = 'raw peak + half-max width';
end

if ~isfinite(peakNm)
    uialert(panel, 'Could not determine a peak position for this ROI.', 'Fit Failed');
    return;
end

peakEv = 1239.841984 / peakNm;
peakIntensity = stats.peakIntensity;

panelAppData = guidata(panel);
if ~isfield(panelAppData, 'trendPoints') || isempty(panelAppData.trendPoints)
    panelAppData.trendPoints = zeros(0, 5);
elseif size(panelAppData.trendPoints, 2) < 5
    pad = zeros(size(panelAppData.trendPoints, 1), 5 - size(panelAppData.trendPoints, 2));
    panelAppData.trendPoints = [panelAppData.trendPoints, pad];
end

panelAppData.trendPoints(end + 1, :) = [excitation, peakNm, fwhmNm, peakEv, peakIntensity];
panelAppData.lastPeakSource = source;
guidata(panel, panelAppData);

mainAppData = guidata(mainFig);
mainAppData.trendPoints = panelAppData.trendPoints;
guidata(mainFig, mainAppData);

odemis.onRefreshTrendPlot(panel, mainFig);
end
