function appData = setFitMode(appData, key, value)
if isempty(key) || ~isstruct(appData)
    return;
end
if ~isfield(appData, 'fitMode') || ~isstruct(appData.fitMode)
    appData.fitMode = struct('total', false, 'roi', false);
end
appData.fitMode.(key) = logical(value);
end
