function tf = isBandDependentMode(mode)
tf = any(strcmp(mode, {'intensity', 'band_ratio'}));
end
