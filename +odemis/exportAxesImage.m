function exportAxesImage(ax, fig, baseName)
[filename, pathname] = uiputfile( ...
    {'*.png', 'PNG (*.png)'; '*.tif', 'TIFF (*.tif)'; '*.pdf', 'PDF (*.pdf)'; ...
    '*.eps', 'EPS (*.eps)'; '*.svg', 'SVG (*.svg)'}, ...
    'Export plot as image', sprintf('%s.png', strrep(baseName, ' ', '_')));

if isequal(filename, 0) || isequal(pathname, 0)
    return;
end

fullpath = fullfile(pathname, filename);
[~, ~, ext] = fileparts(fullpath);
if isempty(ext)
    fullpath = [fullpath '.png'];
    ext = '.png';
end

dpi = 300;

try
    switch lower(ext)
        case {'.png', '.tif', '.tiff'}
            print(fig, fullpath, ['-d' ext(2:end)], sprintf('-r%d', dpi));
        otherwise
            print(fig, fullpath, ['-d' ext(2:end)], '-vector');
    end
catch ME
    errordlg(sprintf('Image export failed: %s', ME.message), 'Export Error');
    return;
end

msgbox(sprintf('Saved to:\n%s', fullpath), 'Export Complete');
end
