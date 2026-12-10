function onExportSelected(fig, ax, which, key, titleText)
switch key
    case 'ometiff'
        odemis.saveROIAsTiff(ax, fig);
    case 'excel'
        odemis.saveSpectrumToExcel(ax, fig, titleText);
    case 'image'
        odemis.exportAxesImage(ax, fig, titleText);
    otherwise
        odemis.saveAxesData(ax, strrep(titleText, ' ', '_'));
end
end
