function restoreSpectrumDisplay(ax, titleText)
stored = ax.UserData;

odemis.clearSpectrumDecorations(ax);

if ~isstruct(stored) || ~isfield(stored, 'wavelengths') || ~isfield(stored, 'intensities')
    return;
end

wavelengths = stored.wavelengths;
intensities = stored.intensities;

plot(ax, wavelengths, intensities, '-', 'LineWidth', 2, ...
    'Color', [0.20, 0.45, 0.85], 'DisplayName', 'Measured');

grid(ax, 'on');
xlabel(ax, 'Wavelength (nm)');
ylabel(ax, 'Intensity');
if nargin >= 2 && ~isempty(titleText)
    title(ax, titleText);
end
xlim(ax, [min(wavelengths), max(wavelengths)]);
ylim(ax, 'auto');

ax.UserData = struct('wavelengths', wavelengths, 'intensities', intensities);
end
