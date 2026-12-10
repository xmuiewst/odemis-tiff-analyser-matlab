function cmap = colormapFor(key, levels)
if nargin < 2 || isempty(levels)
    levels = 256;
end

switch lower(key)
    case 'parula'
        cmap = parula(levels);
    case 'turbo'
        cmap = turbo(levels);
    case 'jet'
        cmap = jet(levels);
    case 'hsv'
        cmap = hsv(levels);
    case 'gray'
        cmap = gray(levels);
    case 'hot'
        cmap = hot(levels);
    case 'bone'
        cmap = bone(levels);
    otherwise
        cmap = parula(levels);
end
end
