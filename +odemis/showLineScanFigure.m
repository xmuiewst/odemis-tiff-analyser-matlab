function showLineScanFigure(~, profile)
mainFig = figure('Name', 'Line Scan Profile', 'NumberTitle', 'off', ...
    'Color', 'white', 'Position', [120, 120, 1000, 760]);

layout = uigridlayout(mainFig, [3, 1]);
layout.RowHeight = {'1x', '1x', '1x'};
layout.Padding = [10, 10, 10, 10];

ax1 = uiaxes(layout);
ax1.Layout.Row = 1;
distanceLabel = 'Distance (nm)';
if isfield(profile, 'distanceUnit') && strcmp(profile.distanceUnit, 'angle')
    distanceLabel = 'Distance (angle units)';
end

plot(ax1, profile.distance_nm, profile.intensity, 'LineWidth', 2, 'Color', [0.85, 0.2, 0.2]);
title(ax1, sprintf('Line Scan Intensity (%.0f units, band %d-%d)', ...
    profile.length_nm, round(profile.band(1)), round(profile.band(2))));
xlabel(ax1, distanceLabel);
ylabel(ax1, 'Integrated counts');
grid(ax1, 'on');
xlim(ax1, [0, profile.length_nm]);

ax2 = uiaxes(layout);
ax2.Layout.Row = 2;
hold(ax2, 'on');
plot(ax2, profile.distance_nm, profile.peakWavelength, 'LineWidth', 2, ...
    'DisplayName', 'Peak wavelength');
plot(ax2, profile.distance_nm, profile.centroid, '--', 'LineWidth', 2, ...
    'DisplayName', 'Centroid');
hold(ax2, 'off');
title(ax2, 'Spectral position along the line');
xlabel(ax2, distanceLabel);
ylabel(ax2, 'Wavelength (nm)');
legend(ax2, 'Location', 'best');
grid(ax2, 'on');
xlim(ax2, [0, profile.length_nm]);

ax3 = uiaxes(layout);
ax3.Layout.Row = 3;
imagesc(ax3, profile.spectra');
axis(ax3, 'xy');
numSteps = size(profile.spectra, 1);
tickIdx = round(linspace(1, numSteps, min(6, numSteps)));
ax3.XTick = tickIdx;
ax3.XTickLabel = arrayfun(@(k) sprintf('%.0f', profile.distance_nm(k)), tickIdx, ...
    'UniformOutput', false);
xlabel(ax3, distanceLabel);
ylabel(ax3, 'Wavelength index');
numWl = numel(profile.wavelengths);
wlTicks = round(linspace(1, numWl, min(6, numWl)));
ax3.YTick = wlTicks;
ax3.YTickLabel = arrayfun(@(k) sprintf('%.0f', profile.wavelengths(k)), wlTicks, ...
    'UniformOutput', false);
ylabel(ax3, 'Wavelength (nm)');
title(ax3, 'Spectral waterfall along the line');
cb = colorbar(ax3);
cb.Label.String = 'Counts';
end
