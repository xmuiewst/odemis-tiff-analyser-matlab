function band = currentBand(fig, data)
band = [];
minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');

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
