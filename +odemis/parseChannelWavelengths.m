function wavelengths = parseChannelWavelengths(omeXML)
wavelengths = [];
if isempty(omeXML)
    return;
end

tokens = regexp(omeXML, '<Channel[^>]*EmissionWavelength="([^"]+)"', 'tokens');
if isempty(tokens)
    return;
end

values = zeros(numel(tokens), 1);
for k = 1:numel(tokens)
    values(k) = str2double(tokens{k}{1});
end

values = values(~isnan(values));
if isempty(values)
    return;
end

values = sort(values);
wavelengths = values(:);
end
