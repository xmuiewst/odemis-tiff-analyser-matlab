function onSpectrumClicked(ax, ~, ~)
fig = ancestor(ax, 'figure');
if isempty(fig)
    return;
end

key = odemis.spectrumFitKey(ax);
if isempty(key)
    return;
end

appData = guidata(fig);
stored = ax.UserData;

if ~isstruct(stored) || ~isfield(stored, 'wavelengths') || ~isfield(stored, 'intensities')
    return;
end

wasOn = odemis.isFitModeOn(appData, key);

if wasOn
    appData = odemis.setFitMode(appData, key, false);
    guidata(fig, appData);
    odemis.restoreSpectrumDisplay(ax, odemis.spectrumTitle(appData, key));
    odemis.showTransientStatus(fig, sprintf('Fit mode OFF (%s spectrum)', key));
    odemis.enableSpectrumClickFit(fig, ax);
    return;
end

appData = odemis.setFitMode(appData, key, true);
guidata(fig, appData);

odemis.annotateSpectrumFit(ax, stored.wavelengths, stored.intensities, 4);
odemis.enableSpectrumClickFit(fig, ax);
odemis.showTransientStatus(fig, sprintf('Fit mode ON (%s spectrum) - click again to stop', key));
end
