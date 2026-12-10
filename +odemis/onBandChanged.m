function onBandChanged(fig)
appData = guidata(fig);

minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
if isempty(minSlider) || isempty(maxSlider)
    return;
end

if minSlider.Value > maxSlider.Value
    maxSlider.Value = minSlider.Value;
end

odemis.updateDisplays(fig);
odemis.drawMainOverlays(fig, guidata(fig));
end
