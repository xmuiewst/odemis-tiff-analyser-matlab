function wavelengthAxis = parseOmeXmlForWavelength(omeXML)
wavelengthAxis = [];

if isempty(omeXML)
    warning('OME-XML is empty');
    return;
end

try
    omeStruct = odemis.xml2struct(omeXML);

    if isfield(omeStruct, 'OME') && isfield(omeStruct.OME, 'Instrument')
        instruments = omeStruct.OME.Instrument;
        if iscell(instruments)
            instruments = instruments{1};
        end

        if isfield(instruments, 'Spectrograph')
            spectrograph = instruments.Spectrograph;
            if isfield(spectrograph, 'Attributes') && isfield(spectrograph.Attributes, 'wavelength')
                centerWavelength = str2double(spectrograph.Attributes.wavelength) * 1e9;
                wavelengthAxis = linspace(centerWavelength - 200, centerWavelength + 200, 1024)';
                return;
            end
        end

        if isfield(omeStruct.OME, 'Image')
            images = omeStruct.OME.Image;
            if iscell(images)
                images = images{1};
            end

            if isfield(images, 'Pixels') && isfield(images.Pixels, 'Channel')
                channels = images.Pixels.Channel;
                if iscell(channels)
                    channels = channels{1};
                end

                if isfield(channels, 'Attributes') && isfield(channels.Attributes, 'EmissionWavelength')
                    centerWavelength = str2double(channels.Attributes.EmissionWavelength);
                    wavelengthAxis = linspace(centerWavelength - 200, centerWavelength + 200, 1024)';
                    return;
                end
            end
        end
    end
catch
end

patterns = {
    '"Spectrograph":\s*{.*?"wavelength":\s*([0-9.e+-]+)'
    '<Channel.*?EmissionWavelength="([^"]+)"'
    '([Ww]avelength)[^0-9]*([0-9.e+-]+)'
    '([0-9]+)\s*[nm]'
    'center.*?([0-9]+)\s*nm'
    'lambda.*?([0-9]+)'
    };

for i = 1:length(patterns)
    tokens = regexp(omeXML, patterns{i}, 'tokens');
    if ~isempty(tokens)
        try
            if i == 1 || i == 2
                wavelengthValue = str2double(tokens{1}{1});
                if i == 1
                    wavelengthValue = wavelengthValue * 1e9;
                end
            else
                wavelengthValue = str2double(tokens{1}{end});
            end

            if ~isnan(wavelengthValue) && wavelengthValue > 0
                wavelengthAxis = linspace(wavelengthValue - 200, wavelengthValue + 200, 1024)';
                return;
            end
        catch
            continue;
        end
    end
end

extraSettingsPattern = '"Spectrograph":\s*{.*?"wavelength":\s*([0-9.e+-]+)';
tokens = regexp(omeXML, extraSettingsPattern, 'tokens');

if ~isempty(tokens)
    try
        centerWavelength = str2double(tokens{1}{1}) * 1e9;
        wavelengthAxis = linspace(centerWavelength - 200, centerWavelength + 200, 1024)';
        return;
    catch
    end
end

warning('Could not determine wavelength from OME-XML, using default 400-800nm range');
wavelengthAxis = linspace(400, 800, 1024)';
end
