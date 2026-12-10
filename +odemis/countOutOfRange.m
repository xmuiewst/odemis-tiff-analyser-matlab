function stats = countOutOfRange(values, climRange)
stats = struct('uv', 0, 'visible', 0, 'ir', 0, 'total', 0, ...
    'uvMin', NaN, 'uvMax', NaN, 'irMin', NaN, 'irMax', NaN, ...
    'range', climRange);

values = double(values(:));
values = values(isfinite(values));
stats.total = numel(values);
if stats.total == 0
    return;
end

low = climRange(1);
high = climRange(2);

isUV = values < low;
isIR = values > high;

stats.uv = sum(isUV);
stats.visible = sum(~isUV & ~isIR);
stats.ir = sum(isIR);

if stats.uv > 0
    stats.uvMin = min(values(isUV));
    stats.uvMax = max(values(isUV));
end
if stats.ir > 0
    stats.irMin = min(values(isIR));
    stats.irMax = max(values(isIR));
end
end
