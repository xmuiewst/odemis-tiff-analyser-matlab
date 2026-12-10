function onAnalysisToolSelected(fig, key)
switch key
    case 'linescan'
        odemis.startLineScan(fig);
    case 'trend'
        odemis.showTrendPanel(fig);
    otherwise
        odemis.showRoiAverageSpectrum(fig);
end
end
