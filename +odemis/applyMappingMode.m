function appData = applyMappingMode(fig, which, appData, quiet)
if nargin < 3 || isempty(appData)
    appData = guidata(fig);
end
if nargin < 4 || isempty(quiet)
    quiet = false;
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

options = odemis.buildMappingOptions(fig, appData, data);

subset = data;
if isRoi
    b = odemis.clampedRoiBounds(appData, size(subset.spectralCube, 1), size(subset.spectralCube, 2));
    if ~b.valid
        return;
    end
    subset.spectralCube = subset.spectralCube(b.rowStart:b.rowEnd, b.colStart:b.colEnd, :);
end

if ~quiet
    hWait = uiprogressdlg(fig, 'Title', 'Computing mapping', ...
        'Message', sprintf('Calculating %s...', mode), 'Indeterminate', 'on', ...
        'Cancelable', 'off');
    drawnow;
end

try
    [map, info] = odemis.computeMappingCube(subset, mode, options);
catch ME
    if ~quiet && exist('hWait', 'var') && isvalid(hWait)
        close(hWait);
    end
    uialert(fig, ME.message, 'Mapping Failed');
    return;
end

if ~quiet && exist('hWait', 'var') && isvalid(hWait)
    close(hWait);
end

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