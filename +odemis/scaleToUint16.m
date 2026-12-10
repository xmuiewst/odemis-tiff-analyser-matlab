function out = scaleToUint16(data, summary)
data = double(data);
peak = max(data(:));
if peak > 65535
    out = uint16(data * (65535 / peak));
    if nargin > 1
        summary.warnings{end + 1} = sprintf( ...
            '%s data exceeded uint16 range and was scaled by %.6f.', ...
            inputname(1), 65535 / peak);
    end
elseif peak <= 0
    out = zeros(size(data), 'uint16');
else
    out = uint16(data);
end
end
