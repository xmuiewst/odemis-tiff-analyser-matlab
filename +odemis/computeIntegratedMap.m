function map = computeIntegratedMap(data)
cube = double(data.spectralCube);
map = sum(cube, 3);
end
