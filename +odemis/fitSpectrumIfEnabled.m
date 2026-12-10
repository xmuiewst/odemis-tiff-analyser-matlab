function fitSpectrumIfEnabled(fig, ax, key)
appData = guidata(fig);

if ~odemis.isFitModeOn(appData, key)
    return;
end

stored = ax.UserData;
if ~isstruct(stored) || ~isfield(stored, 'wavelengths') || ~isfield(stored, 'intensities')
    return;
end

ok = odemis.annotateSpectrumFit(ax, stored.wavelengths, stored.intensities, 4, true);

if ~ok
    odemis.restoreSpectrumDisplay(ax, odemis.spectrumTitle(appData, key));
end

odemis.enableSpectrumClickFit(fig, ax);
end
