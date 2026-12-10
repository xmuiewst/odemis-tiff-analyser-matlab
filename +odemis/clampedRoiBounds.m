function b = clampedRoiBounds(appData, cubeRows, cubeCols)
b = odemis.roiBounds(appData);

if ~b.valid
    return;
end

b.rowStart = max(1, min(cubeRows, b.rowStart));
b.rowEnd = max(1, min(cubeRows, b.rowEnd));
b.colStart = max(1, min(cubeCols, b.colStart));
b.colEnd = max(1, min(cubeCols, b.colEnd));

b.valid = b.rowEnd >= b.rowStart && b.colEnd >= b.colStart;
end
