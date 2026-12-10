function onClearTrendPoints(panel, mainFig)
panelAppData = guidata(panel);
panelAppData.trendPoints = zeros(0, 4);
guidata(panel, panelAppData);

mainAppData = guidata(mainFig);
mainAppData.trendPoints = zeros(0, 4);
guidata(mainFig, mainAppData);

odemis.onRefreshTrendPlot(panel, mainFig);
end
