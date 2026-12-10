function onToolExportSelected(fig, key)
switch key
    case 'cube'
        odemis.onExportCube(fig);
    case 'pubfigure'
        odemis.onExportPublicationFigure(fig);
    otherwise
        odemis.exportAnalysisReport(fig);
end
end
