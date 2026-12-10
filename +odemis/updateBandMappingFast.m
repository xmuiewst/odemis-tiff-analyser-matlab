function ok = updateBandMappingFast(fig, which, appData, lite)
ok = false;

if nargin < 3 || isempty(appData)
    appData = guidata(fig);
end
if nargin < 4 || isempty(lite)
    lite = false;
end

if isempty(appData) || ~isfield(appData, 'simulationData') || isempty(appData.simulationData)
    return;
end

data = odemis.activeData(appData);
band = odemis.currentBand(fig, data);

if strcmp(which, 'total')
    targetTag = 'totalMappingAxes';
else
    targetTag = 'roiMappingAxes';
end

if strcmp(which, 'total')
    targetAx = odemis.fieldOrDefault(appData, 'ax1', []);
else
    targetAx = odemis.fieldOrDefault(appData, 'ax3', []);
end

if isempty(targetAx) || ~isvalid(targetAx)
    targetAx = findobj(fig, 'Tag', targetTag);
end
if isempty(targetAx)
    return;
end

cachedImageField = ['cachedImage_' which];
existing = [];
if isfield(appData, cachedImageField)
    candidate = appData.(cachedImageField);
    if ~isempty(candidate) && all(isvalid(candidate))
        existing = candidate;
    end
end

if isempty(existing)
    existing = findobj(targetAx, 'Type', 'image');
end
if isempty(existing)
    return;
end

map = [];
range = [];
newTitle = '';

if strcmp(which, 'total')
    viewMode = odemis.fieldOrDefault(appData, 'totalView', 'mapping');
    if strcmp(viewMode, 'raw')
        layer = odemis.fieldOrDefault(appData, 'displayMode', 'clband');
        if ~strcmp(layer, 'clband')
            ok = true;
            return;
        end
        [rawMap, label] = odemis.renderLeftMap(data, layer, band);
        if isempty(rawMap)
            return;
        end
        [map, ~] = odemis.prepareDisplayMap(rawMap, layer);
        newTitle = label;
    else
        mode = odemis.fieldOrDefault(appData, 'totalMappingMode', 'intensity');
        if ~odemis.isBandDependentMode(mode)
            ok = true;
            return;
        end
        options = odemis.buildMappingOptions(fig, appData, data);
        [map, info] = odemis.computeMappingCube(data, mode, options);
        newTitle = odemis.mappingTitle(info);
        range = info.range;
    end
else
    if ~isfield(appData, 'roiPoints') || size(appData.roiPoints, 1) ~= 2
        return;
    end
    mode = odemis.fieldOrDefault(appData, 'roiMappingMode', 'intensity');
    if ~odemis.isBandDependentMode(mode)
        ok = true;
        return;
    end

    p1 = appData.roiPoints(1, :);
    p2 = appData.roiPoints(2, :);
    r0 = max(1, min(p1(1), p2(1)));
    r1 = min(size(data.spectralCube, 1), max(p1(1), p2(1)));
    c0 = max(1, min(p1(2), p2(2)));
    c1 = min(size(data.spectralCube, 2), max(p1(2), p2(2)));

    subset = data;
    subset.spectralCube = data.spectralCube(r0:r1, c0:c1, :);

    options = odemis.buildMappingOptions(fig, appData, subset);
    [map, info] = odemis.computeMappingCube(subset, mode, options);
    newTitle = odemis.mappingTitle(info);
    range = info.range;
end

if isempty(map)
    return;
end

existing = existing(1);
if ~isequal(size(existing.CData), size(map))
    return;
end

existing.CData = map;

if ~lite
    if ~isempty(range) && numel(range) == 2 && range(1) < range(2)
        clim(targetAx, range);
    else
        values = double(map(:));
        values = values(isfinite(values));
        if ~isempty(values) && max(values) > min(values)
            clim(targetAx, [min(values), max(values)]);
        end
    end
end

if ~lite
    title(targetAx, newTitle);
end

ok = true;
end