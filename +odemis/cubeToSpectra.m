function spectra = cubeToSpectra(spectralCube, wavelengths)
[rows, cols, ~] = size(spectralCube);
spectra = cell(rows, cols);
for i = 1:rows
    for j = 1:cols
        intensities = double(squeeze(spectralCube(i, j, :)));
        spectra{i, j} = [wavelengths(:), intensities(:)];
    end
end
end
