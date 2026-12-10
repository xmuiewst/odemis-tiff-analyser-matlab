function saveSpectrumToExcel(ax, fig, titleText)
children = get(ax, 'Children');

if isempty(children)
    uialert(fig, 'No spectrum data to save', 'Empty Data');
    return;
end

data = {};
headers = {};

curveCount = 0;
for i = 1:length(children)
    if isa(children(i), 'matlab.graphics.chart.primitive.Line')
        curveCount = curveCount + 1;
        xdata = get(children(i), 'XData');
        ydata = get(children(i), 'YData');

        xdata = xdata(:);
        ydata = ydata(:);

        if ~isempty(children(i).DisplayName)
            curveName = children(i).DisplayName;
        else
            curveName = sprintf('Curve%d', curveCount);
        end

        if curveCount == 1
            data = [xdata, ydata];
            headers = {sprintf('%s_X', curveName), sprintf('%s_Y', curveName)};
        else
            maxRows = max(size(data, 1), length(ydata));

            if size(data, 1) < maxRows
                data = [data; NaN(maxRows - size(data, 1), size(data, 2))];
            end

            if length(ydata) < maxRows
                ydata = [ydata; NaN(maxRows - length(ydata), 1)];
            elseif length(ydata) > maxRows
                ydata = ydata(1:maxRows);
            end

            data = [data, ydata];
            headers = [headers, sprintf('%s_Y', curveName)];
        end
    end
end

if curveCount == 0
    uialert(fig, 'No curve data found in the spectrum', 'No Data');
    return;
end

[filename, pathname] = uiputfile({'*.xlsx', 'Excel Files (*.xlsx)'}, ...
    'Save Spectrum as Excel', ...
    sprintf('%s.xlsx', strrep(titleText, ' ', '_')));

if isequal(filename, 0) || isequal(pathname, 0)
    return;
end

fullpath = fullfile(pathname, filename);

try
    dataTable = array2table(data, 'VariableNames', headers);

    writetable(dataTable, fullpath);

    msgbox(sprintf('Spectrum data saved to:\n%s', fullpath), 'Success', 'help');

catch ME
    errordlg(sprintf('Error saving Excel file: %s', ME.message), 'File Error');
end
end
