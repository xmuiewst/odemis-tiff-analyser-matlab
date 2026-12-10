function info = axisInfo(data)
info = struct('isWavelength', true, 'label', 'Wavelength (nm)', ...
    'units', 'nm', 'mode', 'spectral', 'shortLabel', 'nm');

if ~isstruct(data)
    return;
end

if isfield(data, 'axisIsWavelength')
    info.isWavelength = logical(data.axisIsWavelength);
end
if isfield(data, 'axisLabel') && ~isempty(data.axisLabel)
    info.label = data.axisLabel;
end
if isfield(data, 'axisKind') && strcmp(data.axisKind, 'channel')
    info.isWavelength = false;
    info.units = 'channel';
    info.shortLabel = 'ch';
end
if isfield(data, 'mode') && ~isempty(data.mode)
    info.mode = data.mode;
end
end
