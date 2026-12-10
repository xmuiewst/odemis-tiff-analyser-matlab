function showTransientStatus(fig, text)
label = findobj(fig, 'Tag', 'statusLabel');
if isempty(label)
    return;
end
if isfield(guidata(fig), 'statusText') && ~isempty(guidata(fig).statusText)
    base = guidata(fig).statusText;
    label.Text = sprintf('%s | %s', base, text);
else
    label.Text = text;
end
drawnow;
end
