function tf = mainAxesUsesSpectralGrid(appData)
tf = true;
if ~isstruct(appData)
    return;
end

viewMode = odemis.fieldOrDefault(appData, 'totalView', 'mapping');
if strcmp(viewMode, 'mapping')
    return;
end

layer = odemis.fieldOrDefault(appData, 'displayMode', 'clband');
tf = strcmp(layer, 'clband');
end
