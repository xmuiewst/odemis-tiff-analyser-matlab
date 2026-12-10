function map = computePeakIntensityMap(data)
cube = double(data.spectralCube);
[rows, cols, ~] = size(cube);
map = zeros(rows, cols);

for i = 1:rows
    for j = 1:cols
        spectrum = squeeze(cube(i, j, :));
        map(i, j) = max(spectrum);
    end
end
end
