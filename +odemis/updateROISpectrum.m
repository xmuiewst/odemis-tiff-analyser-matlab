function updateROISpectrum(fig, rowStart, rowEnd, colStart, colEnd)
appData = guidata(fig);

if isfield(appData.simulationData, 'totalSpectra') && ~isempty(appData.simulationData.totalSpectra)
    totalSpectra = 0;
    count = 0;

    for i = rowStart:rowEnd
        for j = colStart:colEnd
            spectrum = appData.simulationData.totalSpectra{i, j};
            if ~isempty(spectrum)
                totalSpectra = totalSpectra + spectrum(:, 2);
                count = count + 1;
            end
        end
    end

    if count > 0
        avgSpectrum = totalSpectra / count;
        wavelength = appData.simulationData.totalSpectra{rowStart, colStart}(:, 1);

        cla(appData.ax4);
        plot(appData.ax4, wavelength, avgSpectrum, 'LineWidth', 2);
        title(appData.ax4, 'ROI Average Spectrum');
        xlabel(appData.ax4, 'Wavelength (nm)');
        ylabel(appData.ax4, 'Intensity');
        grid(appData.ax4, 'on');
    end
end
end
