function [shown, isRgb] = prepareDisplayMap(displayMap, mode)
shown = displayMap;
isRgb = false;

if isempty(displayMap)
    return;
end

if ndims(displayMap) == 3 && size(displayMap, 3) == 3
    isRgb = true;
    if ~isa(displayMap, 'uint8')
        shown = im2uint8(mat2gray(displayMap));
    end
    return;
end

values = double(displayMap(:));
values = values(isfinite(values));
if isempty(values)
    return;
end

if max(values) <= min(values)
    return;
end

lowerPrc = prctile(values, 2);
upperPrc = prctile(values, 99.5);
if upperPrc <= lowerPrc
    upperPrc = max(values);
end

shown = min(max(double(displayMap), lowerPrc), upperPrc);
end
