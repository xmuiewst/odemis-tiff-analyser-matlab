function annotateWavelengthColorbar(cb, visibleClim, outOfRange)
if isempty(cb) || ~isvalid(cb)
    return;
end

uvLevels = 16;
irLevels = 16;
visibleLevels = 256;
if isfield(outOfRange, 'uvLevels')
    uvLevels = outOfRange.uvLevels;
    irLevels = outOfRange.irLevels;
    visibleLevels = outOfRange.visibleLevels;
end

ticks = [400, 450, 500, 550, 600, 650, 700, 750];
span = visibleClim(2) - visibleClim(1);
positions = uvLevels + 1 + (ticks - visibleClim(1)) / span * (visibleLevels - 1);

tickValues = positions;
tickLabels = arrayfun(@(v) sprintf('%d', v), ticks, 'UniformOutput', false);

cmapSize = uvLevels + visibleLevels + irLevels;

if ~isempty(outOfRange) && outOfRange.uv > 0
    tickValues = [uvLevels / 2, tickValues];
    tickLabels = [{'UV'}, tickLabels];
end
if ~isempty(outOfRange) && outOfRange.ir > 0
    tickValues = [tickValues, uvLevels + visibleLevels + irLevels / 2];
    tickLabels = [tickLabels, {'IR'}];
end

tickValues = min(max(tickValues, 1), cmapSize);

try
    cb.Ticks = tickValues;
    cb.TickLabels = tickLabels;
catch
end
end
