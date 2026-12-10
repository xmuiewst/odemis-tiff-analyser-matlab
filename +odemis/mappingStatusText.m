function text = mappingStatusText(info)
if isfield(info, 'outOfRange') && ~isempty(info.outOfRange)
    o = info.outOfRange;
    if o.uv == 0 && o.ir == 0
        text = sprintf('Visible 380-780 nm | all %d px inside the visible range', o.total);
        return;
    end

    pieces = {};
    if o.uv > 0
        pieces{end + 1} = sprintf('UV %d px (%.0f-%.0f nm, dark purple band)', ...
            o.uv, o.uvMin, o.uvMax);
    end
    if o.ir > 0
        pieces{end + 1} = sprintf('IR %d px (%.0f-%.0f nm, dark brown band)', ...
            o.ir, o.irMin, o.irMax);
    end
    text = sprintf('Visible 380-780 nm | out of range: %s', strjoin(pieces, ' | '));
    return;
end

units = '';
if isfield(info, 'units') && ~isempty(info.units)
    units = info.units;
end
text = sprintf('%s (%s)', info.label, units);
end
