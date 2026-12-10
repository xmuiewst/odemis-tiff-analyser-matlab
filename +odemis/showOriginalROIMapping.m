function showOriginalROIMapping(fig)
appData = guidata(fig);

if isempty(appData.originalROIMap)
    uialert(fig, 'No original ROI mapping data available', 'Error');
    return;
end

cla(appData.ax3);
imagesc(appData.ax3, appData.originalROIMap);
colormap(appData.ax3, 'parula');
clim(appData.ax3, 'auto');

minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
if isempty(minSlider) || isempty(maxSlider)
    wavelengthRange = [400, 600];
else
    wavelengthRange = [minSlider.Value, maxSlider.Value];
end

title(appData.ax3, sprintf('ROI Mapping (%d-%d nm)', ...
    round(wavelengthRange(1)), round(wavelengthRange(2))));
colorbar(appData.ax3);
axis(appData.ax3, 'image');

img3 = findobj(appData.ax3, 'Type', 'image');
if ~isempty(img3)
    set(img3, 'ButtonDownFcn', @(src, event) odemis.selectPixelROI(src, event, fig));
end

appData.currentROIMapType = 'intensity';
guidata(fig, appData);
end
