function onAddTrendPoint(panel, mainFig)
mainAppData = guidata(mainFig);

if ~isfield(mainAppData, 'roiPoints') || size(mainAppData.roiPoints, 1) ~= 2
    uialert(panel, 'Select an ROI on the main window first.', 'No ROI');
    return;
end

xEdit = findobj(panel, 'Tag', 'trendXField');
excitation = xEdit.Value;

stats = odemis.computeRoiStats(mainAppData);
if ~stats.gaussianFit.valid
    uialert(panel, 'Spectrum fit failed for this ROI.', 'Fit Failed');
    return;
end

peakNm = stats.gaussianFit.center;
peakEv = 1239.841984 / peakNm;
fwhmNm = stats.gaussianFit.fwhm;

panelAppData = guidata(panel);
panelAppData.trendPoints(end + 1, :) = [excitation, peakNm, fwhmNm, peakEv];
guidata(panel, panelAppData);

mainAppData = guidata(mainFig);
mainAppData.trendPoints = panelAppData.trendPoints;
guidata(mainFig, mainAppData);

odemis.onRefreshTrendPlot(panel, mainFig);
end
