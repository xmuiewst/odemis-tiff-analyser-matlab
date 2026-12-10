function selectPixelROI(src, event, fig)
appData = guidata(fig);

ax = src.Parent;
point = ax.CurrentPoint(1, 1:2);

imgData = get(findobj(ax, 'Type', 'image'), 'CData');
[rows, cols] = size(imgData);

xLim = ax.XLim;
yLim = ax.YLim;

j = round((point(1) - xLim(1)) / (xLim(2) - xLim(1)) * cols);
i = round((point(2) - yLim(1)) / (yLim(2) - yLim(1)) * rows);
i = max(1, min(i, rows));
j = max(1, min(j, cols));

appData.selectedPixelROI = [i, j];
guidata(fig, appData);

odemis.updateROIMappingDisplay(fig);
odemis.updateROISpectrumFromPoint(fig, i, j);
end
