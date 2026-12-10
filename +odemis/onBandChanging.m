function onBandChanging(fig, src, event)
if nargin >= 3 && ~isempty(src) && isvalid(src) && isfield(event, 'Value')
    if isfinite(event.Value)
        src.Value = event.Value;
    end
end

appData = guidata(fig);

if isempty(appData) || ~isfield(appData, 'simulationData') || isempty(appData.simulationData)
    return;
end

minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');

if ~isempty(minSlider) && ~isempty(maxSlider)
    if minSlider.Value >= maxSlider.Value
        if nargin >= 2 && isequal(src, minSlider)
            minSlider.Value = max(minSlider.Limits(1), maxSlider.Value - 1);
        else
            maxSlider.Value = min(maxSlider.Limits(2), minSlider.Value + 1);
        end
    end
end

if ~odemis.liveBandUpdateAffordable(appData, 'total') && ...
        ~odemis.liveBandUpdateAffordable(appData, 'roi')
    return;
end

odemis.refreshBandDependent(fig);
end
