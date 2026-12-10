function bytes = availableMemoryBytes()
bytes = -1;

try
    cmd = 'powershell -NoProfile -NonInteractive -Command "(Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory"';
    [status, txt] = system(cmd);
    if status == 0
        tok = regexp(txt, '(\d+)', 'tokens', 'once');
        if ~isempty(tok)
            kilobyteValue = str2double(tok{1});
            if isfinite(kilobyteValue) && kilobyteValue > 0
                bytes = kilobyteValue * 1024;
                return;
            end
        end
    end
catch
end

try
    cmd = 'powershell -NoProfile -NonInteractive -Command "[int64]((Get-Counter ''\Memory\Available MBytes'').CounterSamples[0].CookedValue)"';
    [status, txt] = system(cmd);
    if status == 0
        tok = regexp(txt, '(\d+)', 'tokens', 'once');
        if ~isempty(tok)
            megabyteValue = str2double(tok{1});
            if isfinite(megabyteValue) && megabyteValue > 0
                bytes = megabyteValue * 1024 * 1024;
                return;
            end
        end
    end
catch
end

try
    m = memory;
    if isfield(m, 'MaxPossibleArrayBytes') && isfinite(m.MaxPossibleArrayBytes)
        bytes = m.MaxPossibleArrayBytes * 0.25;
    end
catch
end
end
