function bytes = availableMemoryBytes()
bytes = -1;
try
    if ispc
        [~, txt] = system('wmic OS get FreePhysicalMemory /Value');
        tok = regexp(txt, 'FreePhysicalMemory=(\d+)', 'tokens', 'once');
        if ~isempty(tok)
            bytes = str2double(tok{1}) * 1024;
            return;
        end
    end
catch
end
try
    if ispc
        m = memory;
        bytes = m.MaxPossibleArrayBytes;
    end
catch
end
end
