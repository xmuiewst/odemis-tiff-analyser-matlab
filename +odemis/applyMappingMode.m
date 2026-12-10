function appData = applyMappingMode(fig, mode, appData)
if nargin < 3 || isempty(appData)
    appData = guidata(fig);
end

if isempty(appData.simulationData) || ~isfield(appData.simulationData, 'spectralCube')
    uialert(fig, 'Import a TIFF file first', 'No Data');
    return;
end

minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
options = struct();
if ~isempty(minSlider) && ~isempty(maxSlider)
    options.band = sort([minSlider.Value, maxSlider.Value]);
end
smoothPopup = findobj(fig, 'Tag', 'roiSmoothPopup');
if ~isempty(smoothPopup) && isfield(appData, 'roiSmoothWindow')
    options.smoothWindow = appData.roiSmoothWindow;
end
if isfield(appData, 'ratioBands') && ~isempty(appData.ratioBands)
    options.ratioBands = appData.ratioBands;
elseif isfield(options, 'band') && numel(options.band) == 2
    band = options.band;
    mid = (band(1) + band(2)) / 2;
    options.ratioBands = [band(1), mid; mid, band(2)];
end

subset = odemis.activeData(appData);
if isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2
    point1 = appData.roiPoints(1, :);
    point2 = appData.roiPoints(2, :);
    r0 = max(1, min(point1(1), point2(1)));
    r1 = min(size(subset.spectralCube, 1), max(point1(1), point2(1)));
    c0 = max(1, min(point1(2), point2(2)));
    c1 = min(size(subset.spectralCube, 2), max(point1(2), point2(2)));
    subset.spectralCube = subset.spectralCube(r0:r1, c0:c1, :);
end

hWait = uiprogressdlg(fig, 'Title', 'Computing mapping', ...
    'Message', sprintf('Calculating %s...', mode), 'Indeterminate', 'on', ...
    'Cancelable', 'off');
drawnow;

try
    [map, info] = odemis.computeMappingCube(subset, mode, options);
catch ME
    close(hWait);
    uialert(fig, ME.message, 'Mapping Failed');
    return;
end
close(hWait);

cli = findobj(fig, 'Tag', 'roiMappingAxes');
if isempty(cli)
    return;
end

cla(cli);
visibleClim = [380, 780];
info.visibleClim = visibleClim;
info.outOfRange = [];

axInfo = odemis.axisInfo(subset);
if ~axInfo.isWavelength && (strcmp(mode, 'peak_wl') || strcmp(mode, 'peak_wl_nm'))
    mode = 'peak_wl_turbo';
    info.label = 'Peak Channel';
    info.units = 'channel';
end

isWavelengthVisibleMode = (strcmp(mode, 'peak_wl') || strcmp(mode, 'peak_wl_nm')) && axInfo.isWavelength;

if isWavelengthVisibleMode
    [cdata, cmap, outOfRange] = odemis.buildVisibleWavelengthImage(map, visibleClim);
    image(cli, cdata, 'CDataMapping', 'direct');
    colormap(cli, cmap);
    clim(cli, [1, size(cmap, 1)]);
    axis(cli, 'image');
    info.outOfRange = outOfRange;

    cb = odemis.ensureColorbar(cli);
    if ~isempty(cb)
        cb.Label.String = 'Wavelength (nm)';
        odemis.annotateWavelengthColorbar(cb, visibleClim, outOfRange);
    end
else
    imagesc(cli, map);
    axis(cli, 'image');
    odemis.applyMappingColormap(cli, mode, info.range);
    cb = odemis.ensureColorbar(cli);
    if ~isempty(cb)
        cb.Label.String = info.units;
    end
end

if ~axInfo.isWavelength
    info.units = 'channel';
    if contains(info.label, 'Wavelength')
        info.label = strrep(info.label, 'Wavelength', 'Channel');
    end
end

title(cli, odemis.mappingTitle(info));

statusText = odemis.mappingStatusText(info);
if strcmp(axInfo.mode, 'angle-resolved')
    statusText = sprintf('%s | angle-resolved dataset', statusText);
    if ~axInfo.isWavelength
        statusText = sprintf('%s | spectral axis uncalibrated (channel index)', statusText);
    end
end
appData.statusText = statusText;
label = findobj(fig, 'Tag', 'statusLabel');
if ~isempty(label)
    label.Text = appData.statusText;
end

img3 = findobj(cli, 'Type', 'image');
if ~isempty(img3)
    set(img3, 'ButtonDownFcn', @(src, event) odemis.selectPixelROI(src, event, fig));
end

appData.currentROIMapType = mode;
appData.currentROIMapData = map;
appData.currentROIMapInfo = info;
appData.originalROIMap = map;
guidata(fig, appData);

odemis.updateROIMappingDisplay(fig);
end
