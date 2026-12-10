function onSpectrumClicked(ax, ~, ~)
stored = ax.UserData;

if isstruct(stored) && isfield(stored, 'wavelengths') && isfield(stored, 'intensities')
    wavelengths = stored.wavelengths;
    intensities = stored.intensities;
elseif isstruct(stored) && isfield(stored, 'fit') && isfield(stored, 'fitted')
    return;
else
    return;
end

maxPeaks = 4;
odemis.annotateSpectrumFit(ax, wavelengths, intensities, maxPeaks);
odemis.enableSpectrumClickFit(ancestor(ax, 'figure'), ax);
end
