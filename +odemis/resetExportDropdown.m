function resetExportDropdown(fig, tag)
if isempty(tag)
    return;
end

dropdown = findobj(fig, 'Tag', tag);
if isempty(dropdown) || ~isvalid(dropdown(1))
    return;
end

try
    dropdown(1).Value = 'none';
catch
end
end
