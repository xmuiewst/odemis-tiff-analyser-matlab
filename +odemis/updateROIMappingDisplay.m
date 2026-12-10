function updateROIMappingDisplay(fig)
appData = guidata(fig);

if isfield(appData, 'roiRect') && isvalid(appData.roiRect)
    delete(appData.roiRect);
end

if isfield(appData, 'selectedPixelROI') && ~isempty(appData.selectedPixelROI)
    i = appData.selectedPixelROI(1);
    j = appData.selectedPixelROI(2);

    hold(appData.ax3, 'on');
    appData.roiRect = rectangle(appData.ax3, 'Position', [j - 0.5, i - 0.5, 1, 1], ...
        'EdgeColor', 'r', 'LineWidth', 2);
    hold(appData.ax3, 'off');

    guidata(fig, appData);
end
end
