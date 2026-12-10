function tf = isFitModeOn(appData, key)
tf = false;
if isempty(key) || ~isstruct(appData)
    return;
end
if isfield(appData, 'fitMode') && isstruct(appData.fitMode) && isfield(appData.fitMode, key)
    tf = logical(appData.fitMode.(key));
end
end
