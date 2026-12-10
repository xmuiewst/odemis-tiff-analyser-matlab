function onExportCube(fig)
appData = guidata(fig);

if isempty(appData.simulationData) || ~isfield(appData.simulationData, 'spectralCube')
    uialert(fig, 'Import a TIFF file first', 'No Data');
    return;
end

[filename, pathname] = uiputfile( ...
    {'*.mat', 'MATLAB data (*.mat)'; '*.h5', 'HDF5 (*.h5)'}, ...
    'Export spectral cube', 'spectral_cube.mat');
if isequal(filename, 0) || isequal(pathname, 0)
    return;
end

fullpath = fullfile(pathname, filename);

hWait = uiprogressdlg(fig, 'Title', 'Exporting', ...
    'Message', 'Writing spectral cube...', 'Indeterminate', 'on');
drawnow;

try
    summary = odemis.exportSpectralCube(appData.simulationData, fullpath);
    close(hWait);
    msgbox(sprintf('Spectral cube exported as %s\n%s\n%.1f MB', ...
        summary.format, fullpath, summary.bytes / 1048576), 'Export Complete');
catch ME
    close(hWait);
    errordlg(sprintf('Cube export failed: %s', ME.message), 'Export Error');
end
end
