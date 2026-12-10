function b = roiBounds(appData)
b = struct('rowStart', 1, 'rowEnd', 0, 'colStart', 1, 'colEnd', 0, 'valid', false);

if ~isfield(appData, 'roiPoints') || size(appData.roiPoints, 1) ~= 2
    return;
end

p1 = appData.roiPoints(1, :);
p2 = appData.roiPoints(2, :);

b.rowStart = min(p1(1), p2(1));
b.rowEnd = max(p1(1), p2(1));
b.colStart = min(p1(2), p2(2));
b.colEnd = max(p1(2), p2(2));
b.valid = true;
end
