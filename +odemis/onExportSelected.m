function onExportSelected(fig, ax, which, key, titleText)
switch key
    case 'odemistiff'
        odemis.saveOdemisTiff(ax, fig);
    case 'croppedtiff'
        odemis.saveROIAsTiff(ax, fig);
    case 'excel'
        odemis.saveSpectrumToExcel(ax, fig, titleText);
    case 'image'
        odemis.exportAxesImage(ax, fig, titleText);
    otherwise
        odemis.saveAxesData(ax, strrep(titleText, ' ', '_'));
end
end
