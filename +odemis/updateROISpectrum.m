function updateROISpectrum(fig, rowStart, rowEnd, colStart, colEnd)
appData = guidata(fig);

activeSim = odemis.activeData(appData);
if isfield(activeSim, 'totalSpectra') && ~isempty(activeSim.totalSpectra)
    totalSpectra = 0;
    count = 0;

    for i = rowStart:rowEnd
        for j = colStart:colEnd
            spectrum = activeSim.totalSpectra{i, j};
            if ~isempty(spectrum)
                totalSpectra = totalSpectra + spectrum(:, 2);
                count = count + 1;
            end
        end
    end

    if count > 0
        avgSpectrum = totalSpectra / count;
        wavelength = activeSim.totalSpectra{rowStart, colStart}(:, 1);

        cla(appData.ax4);
        plot(appData.ax4, wavelength, avgSpectrum, 'LineWidth', 2);
        appData.ax4.UserData = struct('wavelengths', wavelength, 'intensities', avgSpectrum);
        title(appData.ax4, 'ROI Average Spectrum');
        xlabel(appData.ax4, 'Wavelength (nm)');
        ylabel(appData.ax4, 'Intensity');
        grid(appData.ax4, 'on');
        odemis.fitSpectrumIfEnabled(fig, appData.ax4, 'roi');
    end
end
end