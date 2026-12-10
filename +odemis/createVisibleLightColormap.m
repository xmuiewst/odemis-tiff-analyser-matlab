function visibleColormap = createVisibleLightColormap()
nColors = 256;
visibleColormap = zeros(nColors, 3);
wavelengths = linspace(380, 780, nColors);

for i = 1:nColors
    wl = wavelengths(i);
    visibleColormap(i, :) = odemis.wavelength2rgb(wl);
end
end
