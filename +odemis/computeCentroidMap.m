function map = computeCentroidMap(data, pixelRange)
cube = double(data.spectralCube);
wavelengths = data.wavelengths(:);
[rows, cols, ~] = size(cube);

if nargin < 2 || isempty(pixelRange)
    pixelRange = [min(wavelengths), max(wavelengths)];
end

inBand = wavelengths >= pixelRange(1) & wavelengths <= pixelRange(2);
if ~any(inBand)
    inBand = true(size(wavelengths));
end

bandWl = wavelengths(inBand);
map = zeros(rows, cols);

for i = 1:rows
    for j = 1:cols
        spectrum = squeeze(cube(i, j, inBand));
        total = sum(spectrum);
        if total > 0
            map(i, j) = sum(spectrum .* bandWl) / total;
        else
            map(i, j) = 0;
        end
    end
end
end
