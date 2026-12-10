function out = cropSemLayer(data, fieldName, rowStart, rowEnd, colStart, colEnd, ...
        mapRows, mapCols)
out = [];

if ~isstruct(data) || ~isfield(data, fieldName) || isempty(data.(fieldName))
    return;
end

layer = data.(fieldName);
if ~isa(layer, 'uint16') && ~isa(layer, 'uint8')
    layer = uint16(layer);
end

[layerRows, layerCols] = size(layer);

rowFractions = linspace(0, 1, mapRows + 1);
colFractions = linspace(0, 1, mapCols + 1);

r0 = max(1, min(layerRows, round(rowFractions(rowStart) * layerRows) + 1));
r1 = max(r0, min(layerRows, round(rowFractions(rowEnd + 1) * layerRows)));
c0 = max(1, min(layerCols, round(colFractions(colStart) * layerCols) + 1));
c1 = max(c0, min(layerCols, round(colFractions(colEnd + 1) * layerCols)));

out = layer(r0:r1, c0:c1);
end
