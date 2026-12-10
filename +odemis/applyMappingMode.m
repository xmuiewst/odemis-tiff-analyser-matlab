function appData = applyMappingMode(fig, which, appData)
if nargin < 3 || isempty(appData)
    appData = guidata(fig);
end

if isempty(appData.simulationData) || ~isfield(appData.simulationData, 'spectralCube')
    uialert(fig, 'Import a TIFF file first', 'No Data');
    return;
end

isRoi = strcmp(which, 'roi');

if isRoi
    targetTag = 'roiMappingAxes';
    mode = odemis.fieldOrDefault(appData, 'roiMappingMode', 'intensity');
    cmapKey = odemis.fieldOrDefault(appData, 'roiColormap', 'parula');
else
    targetTag = 'totalMappingAxes';
    mode = odemis.fieldOrDefault(appData, 'totalMappingMode', 'intensity');
    cmapKey = odemis.fieldOrDefault(appData, 'totalColormap', 'parula');
end

data = odemis.activeData(appData);
axInfo = odemis.axisInfo(data);

options = struct();
options.band = odemis.currentBand(fig, data);
if isfield(appData, 'roiSmoothWindow') && ~isempty(appData.roiSmoothWindow)
    options.smoothWindow = appData.roiSmoothWindow;
end
if isfield(appData, 'ratioBands') && ~isempty(appData.ratioBands)
    options.ratioBands = appData.ratioBands;
elseif numel(options.band) == 2
    mid = (options.band(1) + options.band(2)) / 2;
    options.ratioBands = [options.band(1), mid; mid, options.band(2)];
end

subset = data;
if isRoi && isfield(appData, 'roiPoints') && size(appData.roiPoints, 1) == 2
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

targetAx = findobj(fig, 'Tag', targetTag);
if isempty(targetAx)
    return;
end

if odemis.isFwhmMode(mode)
    fwhmDropdown = findobj(fig, 'Tag', sprintf('%sFwhmDropdown', which));
    if ~isempty(fwhmDropdown)
        fwhmDropdown.Value = mode;
    end
end

cmapDropdown = findobj(fig, 'Tag', sprintf('%sColormapDropdown', which));
if ~isempty(cmapDropdown)
    validKeys = cmapDropdown.ItemsData;
    if any(strcmp(cmapKey, validKeys))
        cmapDropdown.Value = cmapKey;
    end
end

useVisible = strcmpi(cmapKey, 'visible') && strcmp(mode, 'peak_wl') && axInfo.isWavelength;
if strcmpi(cmapKey, 'visible') && ~axInfo.isWavelength
    cmapKey = 'turbo';
end

if ~axInfo.isWavelength && strcmp(mode, 'peak_wl')
    info.label = 'Peak Channel';
    info.units = 'channel';
end

cla(targetAx);

if useVisible
    visibleClim = [380, 780];
    [cdata, cmap, outOfRange] = odemis.buildVisibleWavelengthImage(map, visibleClim);
    image(targetAx, cdata, 'CDataMapping', 'direct');
    colormap(targetAx, cmap);
    clim(targetAx, [1, size(cmap, 1)]);
    axis(targetAx, 'image');
    cb = odemis.ensureColorbar(targetAx);
    if ~isempty(cb)
        cb.Label.String = 'Wavelength (nm)';
        odemis.annotateWavelengthColorbar(cb, visibleClim, outOfRange);
    end
    info.outOfRange = outOfRange;
else
    imagesc(targetAx, map);
    axis(targetAx, 'image');
    colormap(targetAx, odemis.colormapFor(cmapKey));
    odemis.safeClim(targetAx, info.range);
    cb = odemis.ensureColorbar(targetAx);
    if ~isempty(cb)
        cb.Label.String = info.units;
    end
end

title(targetAx, odemis.mappingTitle(info));

img = findobj(targetAx, 'Type', 'image');
if ~isempty(img)
    if isRoi
        set(img, 'ButtonDownFcn', @(src, event) odemis.selectPixelROI(src, event, fig));
    else
        set(img, 'ButtonDownFcn', @(src, event) odemis.selectPixel(src, event, 'total'));
    end
end

if isRoi
    appData.currentROIMapType = mode;
    appData.currentROIMapData = map;
    appData.currentROIMapInfo = info;
    appData.originalROIMap = map;
else
    appData.currentTotalMapType = mode;
    appData.currentTotalMapData = map;
    appData.currentTotalMapInfo = info;
end

statusText = odemis.mappingStatusText(info);
if strcmp(axInfo.mode, 'angle-resolved')
    statusText = sprintf('%s | angle-resolved dataset', statusText);
end
if ~axInfo.isWavelength
    statusText = sprintf('%s | axis uncalibrated (channel index)', statusText);
end
appData.statusText = statusText;
label = findobj(fig, 'Tag', 'statusLabel');
if ~isempty(label)
    label.Text = statusText;
end

guidata(fig, appData);

if isRoi
    odemis.updateROIMappingDisplay(fig);
end
end
