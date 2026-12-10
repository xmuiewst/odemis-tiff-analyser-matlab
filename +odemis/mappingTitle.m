function text = mappingTitle(info)
text = info.label;
if isfield(info, 'outOfRange') && ~isempty(info.outOfRange)
    o = info.outOfRange;
    parts = {};
    if o.uv > 0
        parts{end + 1} = sprintf('%d UV', o.uv);
    end
    if o.ir > 0
        parts{end + 1} = sprintf('%d IR', o.ir);
    end
    if ~isempty(parts)
        text = sprintf('%s | out of 380-780 nm: %s px', text, strjoin(parts, ', '));
    end
end
end
