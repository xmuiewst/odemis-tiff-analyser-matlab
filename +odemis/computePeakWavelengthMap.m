function map = computePeakWavelengthMap(data)
cube = double(data.spectralCube);
[rows, cols, ~] = size(cube);
map = zeros(rows, cols);

for i = 1:rows
    for j = 1:cols
        spectrum = squeeze(cube(i, j, :));
        [peakValue, idx] = max(spectrum);
        if peakValue > 0
            map(i, j) = data.wavelengths(idx);
        else
            map(i, j) = 0;
        end
    end
end
end
