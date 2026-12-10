function onDisplayModeChanged(fig, mode)
appData = guidata(fig);
appData.displayMode = mode;
guidata(fig, appData);
odemis.updateDisplays(fig);
end
