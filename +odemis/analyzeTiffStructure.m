function [imageTypes, layerDimensions] = analyzeTiffStructure(tiffInfo)
numLayers = length(tiffInfo);
imageTypes = cell(numLayers, 1);
layerDimensions = cell(numLayers, 1);

for i = 1:numLayers
    if isfield(tiffInfo(i), 'PageName') && ~isempty(tiffInfo(i).PageName)
        imageTypes{i} = tiffInfo(i).PageName;
    elseif isfield(tiffInfo(i), 'ImageDescription') && ~isempty(tiffInfo(i).ImageDescription)
        desc = tiffInfo(i).ImageDescription;
        nameMatch = regexp(desc, '<Image[^>]*Name="([^"]+)"', 'tokens');
        if ~isempty(nameMatch)
            imageTypes{i} = nameMatch{1}{1};
        else
            imageTypes{i} = sprintf('Layer_%d', i);
        end
    else
        imageTypes{i} = sprintf('Layer_%d', i);
    end

    layerDimensions{i} = [tiffInfo(i).Width, tiffInfo(i).Height];
end
end
