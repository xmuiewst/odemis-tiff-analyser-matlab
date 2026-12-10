function [displayMap, label] = renderLeftMap(data, mode, band)
switch mode
    case 'survey'
        displayMap = data.surveyMap;
        label = 'SEM Survey (as acquired)';
    case 'concurrent'
        displayMap = data.concurrentMap;
        label = 'SEM Concurrent';
    case 'composited'
        displayMap = data.previewImage;
        label = 'Composited Preview';
    case 'band'
        wavelengths = data.wavelengths(:);
        inBand = wavelengths >= band(1) & wavelengths <= band(2);
        if ~any(inBand)
            inBand = true(size(wavelengths));
        end
        displayMap = sum(double(data.spectralCube(:, :, inBand)), 3);
        label = sprintf('Band Intensity (%d-%d nm)', round(band(1)), round(band(2)));
    otherwise
        wavelengths = data.wavelengths(:);
        inBand = wavelengths >= band(1) & wavelengths <= band(2);
        if ~any(inBand)
            inBand = true(size(wavelengths));
        end
        displayMap = sum(double(data.spectralCube(:, :, inBand)), 3);
        label = sprintf('Secondary Electrons (%d-%d nm)', round(band(1)), round(band(2)));
end

if isempty(displayMap)
    displayMap = [];
    label = sprintf('%s (not available)', label);
end
end
