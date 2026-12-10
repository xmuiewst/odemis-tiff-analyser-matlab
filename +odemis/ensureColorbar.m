function cb = ensureColorbar(ax)
cb = [];
try
    existing = findobj(ancestor(ax, 'figure'), 'Type', 'Colorbar');
    for k = 1:numel(existing)
        if isvalid(existing(k)) && isequal(existing(k).Axes, ax)
            cb = existing(k);
            return;
        end
    end
catch
end

try
    cb = colorbar(ax);
catch
    cb = [];
end
end
