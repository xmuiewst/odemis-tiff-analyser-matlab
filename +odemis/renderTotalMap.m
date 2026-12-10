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

    delete(findobj(ax1, 'Tag', 'selectedPixelMarker'));
    delete(findobj(ax1, 'Tag', 'roiBoxMarker'));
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
            values = double(shown(:));
            values = values(isfinite(values));
            if ~isempty(values) && max(values) > min(values)
                clim(ax1, [min(values), max(values)]);
            else
                clim(ax1, 'auto');
            end
        end
    end

    title(ax1, label);
    axis(ax1, 'image');

    img = findobj(ax1, 'Type', 'image');
    usesSpectralGrid = odemis.mainAxesUsesSpectralGrid(appData);
    if ~isempty(img)
        if usesSpectralGrid
            set(img, 'ButtonDownFcn', @(src, event) odemis.selectPixel(src, event, 'total'));
        else
            set(img, 'ButtonDownFcn', '');
        end
    end

    if isRgb
        colorbar(ax1, 'off');
    else
        cb = odemis.ensureColorbar(ax1);
        if ~isempty(cb)
            cb.Label.String = 'counts';
        end
    end

    appData.currentTotalMapType = ['raw:' layer];
    if usesSpectralGrid
        appData.statusText = sprintf('Main panel: raw layer "%s" (pixel picking enabled)', label);
    else
        appData.statusText = sprintf(['Main panel: raw layer "%s" (different pixel grid; ' ...
            'pixel picking and ROI overlay disabled)'], label);
    end
    statusLabel = findobj(fig, 'Tag', 'statusLabel');
    if ~isempty(statusLabel)
        statusLabel.Text = appData.statusText;
    end

    guidata(fig, appData);
    return;
end

appData = odemis.applyMappingMode(fig, 'total', appData);
odemis.drawMainOverlays(fig, appData);
end
