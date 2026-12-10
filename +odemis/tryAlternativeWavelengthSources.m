function wavelengthAxis = tryAlternativeWavelengthSources(omeXML, tiffInfo, numWavelengthLayers)
wavelengthAxis = [];
for i = 1:length(tiffInfo)
    if isfield(tiffInfo(i), 'PageName') && ...
            contains(tiffInfo(i).PageName, 'Spectrum', 'IgnoreCase', true)
        if isfield(tiffInfo(i), 'UnknownTags')
            tags = tiffInfo(i).UnknownTags;
            for j = 1:length(tags)
                if contains(tags(j).Name, 'wave', 'IgnoreCase', true) && ~isempty(tags(j).Value)
                    try
                        if isnumeric(tags(j).Value)
                            wavelengthValue = tags(j).Value;
                        else
                            wavelengthValue = str2double(tags(j).Value);
                        end
                        if ~isnan(wavelengthValue) && wavelengthValue > 0
                            wavelengthAxis = linspace(wavelengthValue - 200, ...
                                wavelengthValue + 200, numWavelengthLayers)';
                            return;
                        end
                    catch
                    end
                end
            end
        end
    end
end

if ~isempty(omeXML)
    rangePattern = '([0-9]+)\s*[-–]\s*([0-9]+)\s*nm';
    rangeMatch = regexp(omeXML, rangePattern, 'tokens');
    if ~isempty(rangeMatch)
        try
            startWL = str2double(rangeMatch{1}{1});
            endWL = str2double(rangeMatch{1}{2});
            wavelengthAxis = linspace(startWL, endWL, numWavelengthLayers)';
            return;
        catch
        end
    end
end
end
