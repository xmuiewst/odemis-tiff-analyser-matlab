function saveAxesData(ax, name)
[file, path] = uiputfile({'*.png'; '*.jpg'; '*.fig'; '*.mat'; '*.xlsx'; '*.pdf'; '*.eps'; '*.svg'}, ...
    'Save Data', [name, '.png']);

if isequal(file, 0) || isequal(path, 0)
    return;
end

[~, ~, ext] = fileparts(file);
fullPath = fullfile(path, file);

switch lower(ext)
    case {'.png', '.jpg'}
        currentTitle = get(get(ax, 'Title'), 'String');
        title(ax, '');
        exportgraphics(ax, fullPath, 'Resolution', 300);
        title(ax, currentTitle);
    case '.fig'
        newFig = figure('Visible', 'off');
        newAx = copyobj(ax, newFig);
        set(newAx, 'Units', 'normalized', 'Position', [0.1, 0.1, 0.8, 0.8]);
        savefig(newFig, fullPath);
        close(newFig);
    case '.mat'
        data = get(ax, 'Children');
        save(fullPath, 'data');
    case '.xlsx'
        children = get(ax, 'Children');
        data = [];
        for i = 1:length(children)
            if isa(children(i), 'matlab.graphics.chart.primitive.Line')
                xdata = get(children(i), 'XData');
                ydata = get(children(i), 'YData');
                data = [xdata(:), ydata(:)];
                break;
            end
        end
        if isempty(data)
            imageObj = findobj(ax, 'Type', 'image');
            if ~isempty(imageObj)
                data = double(imageObj(1).CData);
                writecell({'Image CData'}, fullPath);
                writematrix(data, fullPath, 'Range', 'A2');
                return;
            end
            uialert(ancestor(ax, 'figure'), ...
                'Nothing numeric on this axis to export to Excel.', 'No Data');
            return;
        end
        headers = {'Wavelength (nm)', 'Intensity'};
        dataCell = [headers; num2cell(data)];
        writecell(dataCell, fullPath);

    case {'.pdf', '.eps', '.svg'}
        set(ax, 'Units', 'normalized');

        figTemp = figure('Visible', 'off', 'Units', 'normalized');
        axCopy = copyobj(ax, figTemp);
        set(axCopy, ...
            'Position', [0.1 0.1 0.8 0.8], ...
            'FontSize', 10, ...
            'LineWidth', 0.5, ...
            'Box', 'on');

        cbarOriginal = findobj(ax.Parent, 'Type', 'colorbar', 'Axes', ax);
        if ~isempty(cbarOriginal)
            cbarNew = colorbar(axCopy, 'Location', cbarOriginal.Location);
            cbarNew.Label.String = cbarOriginal.Label.String;
            cbarNew.Limits = cbarOriginal.Limits;
            cbarNew.Ticks = cbarOriginal.Ticks;
            cbarNew.TickLabels = cbarOriginal.TickLabels;
            cbarNew.FontSize = 10;
            cbarNew.LineWidth = 0.5;
        end
        title(axCopy, '');
        xlabel(axCopy, ax.XLabel.String, 'FontSize', 10);
        ylabel(axCopy, ax.YLabel.String, 'FontSize', 10);

        switch lower(ext)
            case '.pdf'
                print(figTemp, fullPath, '-dpdf', '-vector', '-fillpage');
            case '.eps'
                print(figTemp, fullPath, '-depsc', '-vector', '-tiff');
            case '.svg'
                saveas(figTemp, fullPath, 'svg');
        end

        close(figTemp);
end
end
