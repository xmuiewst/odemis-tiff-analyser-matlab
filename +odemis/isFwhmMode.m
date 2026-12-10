function tf = isFwhmMode(mode)
tf = any(strcmp(mode, {'fwhm', 'fwhm_gauss', 'fwhm_lorentz'}));
end
