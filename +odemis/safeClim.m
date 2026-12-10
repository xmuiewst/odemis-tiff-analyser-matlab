function safeClim(ax, limits)
if nargin < 2 || isempty(limits) || numel(limits) ~= 2
    try
        clim(ax, 'auto');
    catch
    end
    return;
end

limits = sort(double(limits(:)'));
if any(~isfinite(limits)) || limits(1) >= limits(2)
    try
        clim(ax, 'auto');
    catch
    end
    return;
end

try
    clim(ax, limits);
catch
end
end
