function band = currentBand(fig, data)
band = [];

minSlider = [];
maxSlider = [];

if ~isempty(fig) && isvalid(fig)
    appData = guidata(fig);

    if isstruct(appData)
        if isfield(appData, 'liveBand') && numel(appData.liveBand) == 2
            liveBand = sort(appData.liveBand);
            if liveBand(1) < liveBand(2)
                band = liveBand;
                return;
            end
        end

        if isfield(appData, 'minWavelengthSlider') && isvalid(appData.minWavelengthSlider)
            minSlider = appData.minWavelengthSlider;
        end
        if isfield(appData, 'maxWavelengthSlider') && isvalid(appData.maxWavelengthSlider)
            maxSlider = appData.maxWavelengthSlider;
        end
    end

    if isempty(minSlider) || isempty(maxSlider)
        minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
        maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
        if ~isempty(minSlider) && ~isempty(maxSlider) && isstruct(appData)
            appData.minWavelengthSlider = minSlider;
            appData.maxWavelengthSlider = maxSlider;
            guidata(fig, appData);
        end
    end
end

if ~isempty(minSlider) && ~isempty(maxSlider)
    band = sort([minSlider.Value, maxSlider.Value]);
end

if isempty(band) || numel(band) ~= 2 || band(1) >= band(2)
    if nargin > 1 && isfield(data, 'wavelengths') && ~isempty(data.wavelengths)
        band = [min(data.wavelengths), max(data.wavelengths)];
    else
        band = [400, 700];
    end
end
end
