function key = spectrumFitKey(ax)
key = '';
if isempty(ax) || ~isvalid(ax)
    return;
end
tag = ax.Tag;
if strcmp(tag, 'totalSpectrumAxes')
    key = 'total';
elseif strcmp(tag, 'roiSpectrumAxes')
    key = 'roi';
end
end
