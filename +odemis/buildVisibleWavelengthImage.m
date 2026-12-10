function [cdata, cmap, stats] = buildVisibleWavelengthImage(map, climRange)
low = climRange(1);
high = climRange(2);
uvLevels = 16;
irLevels = 16;
visibleLevels = 256;

stats = odemis.countOutOfRange(map, climRange);

visibleCmap = odemis.createVisibleLightColormap();
uvCmap = localRamp([0.00, 0.00, 0.00], [0.30, 0.00, 0.30], uvLevels);
irCmap = localRamp([0.30, 0.00, 0.00], [0.45, 0.22, 0.00], irLevels);
cmap = [uvCmap; visibleCmap; irCmap];

stats.uvLevels = uvLevels;
stats.irLevels = irLevels;
stats.visibleLevels = visibleLevels;
stats.cmapSize = size(cmap, 1);

values = double(map);
isUV = values < low;
isIR = values > high;
isVisible = ~isUV & ~isIR;

cdata = ones(size(values));

if any(isVisible(:))
    clamped = min(max(values, low), high);
    t = (clamped - low) / (high - low);
    cdata(isVisible) = uvLevels + 1 + t(isVisible) * (visibleLevels - 1);
end

if any(isUV(:))
    uvValues = values(isUV);
    if low > min(uvValues)
        t = (uvValues - min(uvValues)) / (low - min(uvValues));
    else
        t = zeros(numel(uvValues), 1);
    end
    cdata(isUV) = 1 + t * (uvLevels - 1);
end

if any(isIR(:))
    irValues = values(isIR);
    if max(irValues) > high
        t = (irValues - high) / (max(irValues) - high);
    else
        t = zeros(numel(irValues), 1);
    end
    cdata(isIR) = uvLevels + visibleLevels + t * (irLevels - 1);
end
end

function ramp = localRamp(fromColor, toColor, levels)
if levels < 2
    ramp = toColor;
    return;
end
t = linspace(0, 1, levels)';
ramp = (1 - t) * fromColor + t * toColor;
end
