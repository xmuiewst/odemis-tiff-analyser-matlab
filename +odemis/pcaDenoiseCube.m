function [denoised, info] = pcaDenoiseCube(spectralCube, numComponents)
info = struct('numComponents', 0, 'explainedVariance', [], 'totalComponents', 0, 'valid', false);

if isempty(spectralCube)
    denoised = spectralCube;
    return;
end

[rows, cols, numWavelengths] = size(spectralCube);
if numWavelengths < 4
    denoised = spectralCube;
    return;
end

flat = double(reshape(spectralCube, rows * cols, numWavelengths));

if nargin < 2 || isempty(numComponents)
    numComponents = min(8, numWavelengths);
end
numComponents = max(1, min(round(numComponents), numWavelengths));

centered = flat - mean(flat, 1);

try
    [u, s, v] = svd(centered, 'econ');
catch
    denoised = spectralCube;
    return;
end

eigenvalues = diag(s) .^ 2;
totalVariance = sum(eigenvalues);
if totalVariance <= 0
    denoised = spectralCube;
    return;
end

keep = 1:numComponents;
reconstructed = u(:, keep) * s(keep, keep) * v(:, keep)';
reconstructed = reconstructed + mean(flat, 1);

reconstructed = max(reconstructed, 0);
denoised = reshape(reconstructed, rows, cols, numWavelengths);

if isa(spectralCube, 'uint16')
    denoised = uint16(min(round(denoised), 65535));
end

info.numComponents = numComponents;
info.totalComponents = numWavelengths;
info.explainedVariance = eigenvalues(keep) / totalVariance;
info.valid = true;
end
