function appData = renderTotalMap(fig, appData)
if nargin < 2 || isempty(appData)
    appData = guidata(fig);
end

data = odemis.activeData(appData);
ax1 = findobj(fig, 'Tag', 'totalMappingAxes');
if isempty(ax1)
    return;
end

viewMode = odemis.fieldOrDefault(appData, 'totalView', 'mapping');

if strcmp(viewMode, 'raw')
    layer = odemis.fieldOrDefault(appData, 'displayMode', 'clband');
    band = odemis.currentBand(fig, data);
    [displayMap, label] = odemis.renderLeftMap(data, layer, band);

    cla(ax1);
    isRgb = false;

    if ~isempty(displayMap)
        [shown, isRgb] = odemis.prepareDisplayMap(displayMap, layer);
        if isRgb
            image(ax1, shown);
        else
            imagesc(ax1, shown);
            colormap(ax1, odemis.colormapFor( ...
                odemis.fieldOrDefault(appData, 'totalColormap', 'parula')));
        end
    end

    title(ax1, label);
    axis(ax1, 'image');

    img = findobj(ax1, 'Type', 'image');
    if ~isempty(img)
        set(img, 'ButtonDownFcn', @(src, event) odemis.selectPixel(src, event, 'total'));
    end

    if isRgb
        colorbar(ax1, 'off');
    else
        cb = odemis.ensureColorbar(ax1);
        if ~isempty(cb)
            cb.Label.String = '';
        end
    end

    appData.currentTotalMapType = ['raw:' layer];
    appData.statusText = sprintf('Main panel: raw layer "%s"', label);
    label2 = findobj(fig, 'Tag', 'statusLabel');
    if ~isempty(label2)
        label2.Text = appData.statusText;
    end

    guidata(fig, appData);
    return;
end

appData = odemis.applyMappingMode(fig, 'total', appData);
end
