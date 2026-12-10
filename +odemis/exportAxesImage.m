function exportAxesImage(ax, fig, baseName)
if isempty(ax) || ~isvalid(ax)
    uialert(fig, 'Nothing to export.', 'Export Error');
    return;
end

dpi = 300;
safeName = regexprep(baseName, '[^A-Za-z0-9_\-]', '_');
if isempty(safeName)
    safeName = 'plot';
end

[filename, pathname] = uiputfile( ...
    {'*.png', 'PNG (*.png)'; '*.tif', 'TIFF (*.tif)'; '*.pdf', 'PDF vector (*.pdf)'; ...
     '*.jpg', 'JPEG (*.jpg)'; '*.emf', 'EMF vector (*.emf)'}, ...
    'Export plot as image', sprintf('%s.png', safeName));

if isequal(filename, 0) || isequal(pathname, 0)
    return;
end

fullpath = fullfile(pathname, filename);
[~, ~, ext] = fileparts(fullpath);
if isempty(ext)
    fullpath = [fullpath '.png'];
    ext = '.png';
end

try
    switch lower(ext)
        case {'.pdf', '.emf'}
            exportgraphics(ax, fullpath, 'ContentType', 'vector');
        otherwise
            exportgraphics(ax, fullpath, 'Resolution', dpi);
    end
catch ME
    errordlg(sprintf('Image export failed: %s', ME.message), 'Export Error');
    return;
end

if ~exist(fullpath, 'file')
    errordlg('Image export failed: the file was not created.', 'Export Error');
    return;
end

msgbox(sprintf('Saved to:\n%s', fullpath), 'Export Complete');
end
