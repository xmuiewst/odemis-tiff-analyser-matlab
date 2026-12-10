function enableSpectrumClickFit(fig, ax)
try
    ax.ButtonDownFcn = @(src, event) odemis.onSpectrumClicked(src, event, fig);
    kids = ax.Children;
    for k = 1:numel(kids)
        try
            kids(k).ButtonDownFcn = @(src, event) odemis.onSpectrumClicked(ax, event, fig);
        catch
        end
    end
catch
end
end
