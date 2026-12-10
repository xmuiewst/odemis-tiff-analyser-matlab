function updateROISpectrumFromPoint(fig, i, j)
appData = guidata(fig);

point1 = appData.roiPoints(1, :);
point2 = appData.roiPoints(2, :);
rowStart = min(point1(1), point2(1));
colStart = min(point1(2), point2(2));

orig_i = rowStart + i - 1;
orig_j = colStart + j - 1;

activeSim = odemis.activeData(appData);
if isfield(activeSim, 'totalSpectra') && ~isempty(activeSim.totalSpectra)
    spectrum = activeSim.totalSpectra{orig_i, orig_j};
    if ~isempty(spectrum)
        cla(appData.ax4);
        plot(appData.ax4, spectrum(:, 1), spectrum(:, 2), 'LineWidth', 2);
        appData.ax4.UserData = struct('wavelengths', spectrum(:, 1), 'intensities', spectrum(:, 2));
        title(appData.ax4, sprintf('ROI Point Spectrum (Pixel [%d, %d])', i, j));
        xlabel(appData.ax4, 'Wavelength (nm)');
        ylabel(appData.ax4, 'Intensity');
        grid(appData.ax4, 'on');
        odemis.fitSpectrumIfEnabled(fig, appData.ax4, 'roi');
    end
end
end