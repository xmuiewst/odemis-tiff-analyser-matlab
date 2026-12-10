function value = estimateBaseline(intensities)
intensities = double(intensities(:));
value = 0;

n = numel(intensities);
if n < 4
    if n > 0
        value = max(0, min(intensities));
    end
    return;
end

edgeCount = max(3, round(n * 0.1));
edgeCount = min(edgeCount, floor(n / 2));
if edgeCount < 1
    return;
end

edges = [intensities(1:edgeCount); intensities(end - edgeCount + 1:end)];
candidate = prctile(edges, 25);

if isscalar(candidate) && isfinite(candidate) && candidate > 0
    value = candidate;
end
end
