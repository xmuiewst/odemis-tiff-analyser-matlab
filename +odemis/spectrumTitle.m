function text = spectrumTitle(appData, key)
switch key
    case 'total'
        i = 1;
        j = 1;
        if isfield(appData, 'selectedPixelTotal') && numel(appData.selectedPixelTotal) == 2
            i = appData.selectedPixelTotal(1);
            j = appData.selectedPixelTotal(2);
        end
        text = sprintf('Spectrum at pixel [%d, %d]', i, j);
    otherwise
        text = 'ROI Spectrum';
end
end
