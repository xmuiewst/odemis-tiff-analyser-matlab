function onBandChanging(fig, src, event)
appData = guidata(fig);

if isempty(appData) || ~isfield(appData, 'simulationData') || isempty(appData.simulationData)
    return;
end

minSlider = odemis.fieldOrDefault(appData, 'minWavelengthSlider', []);
maxSlider = odemis.fieldOrDefault(appData, 'maxWavelengthSlider', []);

if isempty(minSlider) || ~isvalid(minSlider) || isempty(maxSlider) || ~isvalid(maxSlider)
    minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
    maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
end

if isempty(minSlider) || isempty(maxSlider)
    return;
end

if nargin >= 3 && ~isempty(src) && isvalid(src) && isfield(event, 'Value') && isfinite(event.Value)
    tag = '';
    if isprop(src, 'Tag')
        tag = src.Tag;
    end

    newValue = event.Value;

    if strcmp(tag, 'maxWavelengthSlider')
        lowEdge = minSlider.Value;
        highEdge = newValue;
    else
        lowEdge = newValue;
        highEdge = maxSlider.Value;
    end

    if lowEdge >= highEdge
        if strcmp(tag, 'maxWavelengthSlider')
            highEdge = lowEdge + 1;
        else
            lowEdge = highEdge - 1;
        end
    end

    appData.liveBand = sort([lowEdge, highEdge]);
    guidata(fig, appData);
    appData = guidata(fig);
end

odemis.refreshBandDependent(fig, true);
end
