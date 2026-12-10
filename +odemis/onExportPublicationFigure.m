function onExportPublicationFigure(fig)
appData = guidata(fig);

if isempty(appData.simulationData) || ~isfield(appData.simulationData, 'spectralCube')
    uialert(fig, 'Import a TIFF file first', 'No Data');
    return;
end

[filename, pathname] = uiputfile( ...
    {'*.png', 'PNG (*.png)'; '*.tif', 'TIFF (*.tif)'; '*.pdf', 'PDF (*.pdf)'; '*.eps', 'EPS (*.eps)'}, ...
    'Export publication figure', 'figure.png');
if isequal(filename, 0) || isequal(pathname, 0)
    return;
end

fullpath = fullpathBuild(pathname, filename);

map = [];
label = '';
units = '';
options = struct('dpi', 600);

if isfield(appData, 'currentROIMapData') && ~isempty(appData.currentROIMapData)
    map = appData.currentROIMapData;
    if isfield(appData, 'currentROIMapInfo')
        info = appData.currentROIMapInfo;
        label = info.label;
        units = info.units;
        options.clim = info.range;
        if strcmp(appData.currentROIMapType, 'peak_wl')
            options.cmap = odemis.createVisibleLightColormap();
            options.clim = [380, 780];
        end
    end
else
    map = odemis.computePeakWavelengthMap(appData.simulationData);
    label = 'Peak Wavelength';
    units = 'nm';
end

pixelSize = NaN;
data = odemis.activeData(appData);
axInfo = odemis.axisInfo(data);

if strcmp(axInfo.mode, 'angle-resolved')
    pixelSize = NaN;
    options.title = sprintf('%s (angle-resolved, no scale bar)', label);
    if ~axInfo.isWavelength
        options.unitLabel = 'channel';
    end
elseif isfield(data, 'meta') && isfield(data.meta, 'physicalSizeX') && ...
        numel(data.meta.physicalSizeX) >= 4 && isfinite(data.meta.physicalSizeX(4))
    pixelSize = data.meta.physicalSizeX(4);
end

options.title = label;
options.unitLabel = units;
options.pixelSize_um = pixelSize;

if isfield(appData, 'statusText')
    options.title = label;
end

hWait = uiprogressdlg(fig, 'Title', 'Exporting', ...
    'Message', 'Rendering publication figure...', 'Indeterminate', 'on');
drawnow;

try
    summary = odemis.exportPublicationFigure(map, fullpath, options);
    close(hWait);
    message = sprintf('Figure written to:\n%s\n%d dpi', fullpath, summary.dpi);
    if isfinite(summary.scaleBarUm)
        message = sprintf('%s\nscale bar: %g um', message, summary.scaleBarUm);
    end
    msgbox(message, 'Export Complete');
catch ME
    close(hWait);
    errordlg(sprintf('Figure export failed: %s', ME.message), 'Export Error');
end
end

function fullpath = fullpathBuild(pathname, filename)
[~, ~, ext] = fileparts(filename);
if isempty(ext)
    filename = [filename '.png'];
end
fullpath = fullfile(pathname, filename);
end
