function clearSpectrumDecorations(ax)
if isempty(ax) || ~isvalid(ax)
    return;
end

stored = ax.UserData;

if isstruct(stored)
    for field = {'textHandles', 'decorationHandles'}
        if isfield(stored, field{1})
            handles = stored.(field{1});
            for k = 1:numel(handles)
                try
                    if isvalid(handles(k))
                        delete(handles(k));
                    end
                catch
                end
            end
        end
    end
end

descendants = findall(ax);

for k = 1:numel(descendants)
    try
        if ~isequal(descendants(k), ax)
            delete(descendants(k));
        end
    catch
    end
end
end
