function meta = parseOmeMetadata(omeXML)
meta = struct();
meta.omeXML = omeXML;
meta.instrumentBlock = '';
meta.imageBlocks = {};
meta.imageNames = {};
meta.imageExtraSettings = {};
meta.acquisitionDate = '';
meta.extraSettings = '';
meta.objectiveIds = {};
meta.physicalSizeX = [];
meta.physicalSizeY = [];
meta.positionX = [];
meta.positionY = [];

if isempty(omeXML)
    return;
end

instrument = regexp(omeXML, '<Instrument[^>]*>.*?</Instrument>', 'match', 'once');
if ~isempty(instrument)
    meta.instrumentBlock = instrument;
end

blocks = regexp(omeXML, '<Image [^>]*>.*?</Image>', 'match');
if ~isempty(blocks)
    meta.imageBlocks = blocks;
    n = numel(blocks);
    names = cell(1, n);
    extras = cell(1, n);
    objIds = cell(1, n);
    px = nan(1, n);
    py = nan(1, n);
    posX = nan(1, n);
    posY = nan(1, n);

    for k = 1:n
        nameToken = regexp(blocks{k}, '<Image [^>]*Name="([^"]*)"', 'tokens', 'once');
        if ~isempty(nameToken)
            names{k} = nameToken{1};
        else
            names{k} = '';
        end

        extraToken = regexp(blocks{k}, '<ExtraSettings>(.*?)</ExtraSettings>', 'tokens', 'once');
        if ~isempty(extraToken)
            extras{k} = extraToken{1};
        else
            extras{k} = '';
        end

        objToken = regexp(blocks{k}, '<ObjectiveSettings [^>]*ID="([^"]*)"', 'tokens', 'once');
        if ~isempty(objToken)
            objIds{k} = objToken{1};
        else
            objIds{k} = '';
        end

        pxToken = regexp(blocks{k}, '<Pixels [^>]*PhysicalSizeX="([^"]*)"', 'tokens', 'once');
        if ~isempty(pxToken)
            px(k) = str2double(pxToken{1});
        end

        pyToken = regexp(blocks{k}, '<Pixels [^>]*PhysicalSizeY="([^"]*)"', 'tokens', 'once');
        if ~isempty(pyToken)
            py(k) = str2double(pyToken{1});
        end

        xToken = regexp(blocks{k}, '<Plane [^>]*PositionX="([^"]*)"', 'tokens', 'once');
        if ~isempty(xToken)
            posX(k) = str2double(xToken{1});
        end

        yToken = regexp(blocks{k}, '<Plane [^>]*PositionY="([^"]*)"', 'tokens', 'once');
        if ~isempty(yToken)
            posY(k) = str2double(yToken{1});
        end
    end

    meta.imageNames = names;
    meta.imageExtraSettings = extras;
    meta.objectiveIds = objIds;
    meta.physicalSizeX = px;
    meta.physicalSizeY = py;
    meta.positionX = posX;
    meta.positionY = posY;
end

firstBlock = regexp(omeXML, '<Image [^>]*>.*?</Image>', 'match', 'once');
if ~isempty(firstBlock)
    dateToken = regexp(firstBlock, '<AcquisitionDate>([^<]*)</AcquisitionDate>', 'tokens', 'once');
    if ~isempty(dateToken)
        meta.acquisitionDate = strtrim(dateToken{1});
    end
end

settingsToken = regexp(omeXML, '<ExtraSettings>(.*?)</ExtraSettings>', 'tokens', 'once');
if ~isempty(settingsToken)
    meta.extraSettings = settingsToken{1};
end
end
