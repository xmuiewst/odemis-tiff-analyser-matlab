function onExportSelected(fig, ax, which, key, titleText)
dropdownTag = '';
if strcmp(which, 'spectrum')
    dropdownTag = sprintf('spectrumExportDropdown_%s', ax.Tag);
else
    dropdownTag = sprintf('%sExportDropdown', which);
end

resetDropdown = @() odemis.resetExportDropdown(fig, dropdownTag);

switch key
    case 'odemistiff'
        resetDropdown();
        odemis.saveOdemisTiff(ax, fig);
    case 'croppedtiff'
        resetDropdown();
        odemis.saveROIAsTiff(ax, fig);
    case 'excel'
        resetDropdown();
        odemis.saveSpectrumToExcel(ax, fig, titleText);
    case 'image'
        resetDropdown();
        odemis.exportAxesImage(ax, fig, titleText);
    case 'imagedata'
        resetDropdown();
        odemis.saveAxesData(ax, strrep(titleText, ' ', '_'));
    otherwise
end
end
