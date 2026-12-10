function summary = exportPublicationFigure(map, fullpath, options)
summary = struct('fullpath', fullpath, 'dpi', 600, 'ok', false, ...
    'scaleBarUm', NaN, 'widthPx', 0, 'heightPx', 0);

if nargin < 3 || isempty(options)
    options = struct();
end

dpi = 600;
if isfield(options, 'dpi') && ~isempty(options.dpi)
    dpi = options.dpi;
end

colormapName = 'parula';
if isfield(options, 'colormapName') && ~isempty(options.colormapName) && ...
        ~isstrprop(options.colormapName(1), 'digit')
    colormapName = options.colormapName;
end

unitLabel = '';
if isfield(options, 'unitLabel')
    unitLabel = options.unitLabel;
end

figureTitle = '';
if isfield(options, 'title')
    figureTitle = options.title;
end

pixelSize_um = NaN;
if isfield(options, 'pixelSize_um')
    pixelSize_um = options.pixelSize_um;
end

climits = [];
if isfield(options, 'clim') && numel(options.clim) == 2
    climits = options.clim;
end

customCmap = [];
if isfield(options, 'cmap') && ~isempty(options.cmap)
    customCmap = options.cmap;
end

[rows, cols] = size(map);
summary.widthPx = cols;
summary.heightPx = rows;
summary.dpi = dpi;

axWidthIn = 2.9;
axHeightIn = axWidthIn * rows / max(cols, 1);
axWidthIn = min(axWidthIn, 2.9);
if axHeightIn > 3.4
    axHeightIn = 3.4;
    axWidthIn = axHeightIn * cols / max(rows, 1);
end

leftMarginIn = 0.05;
bottomMarginIn = 0.05;
titleSpaceIn = 0.22;
cbarSpaceIn = 0.62;

figWidthIn = leftMarginIn + axWidthIn + cbarSpaceIn;
figHeightIn = bottomMarginIn + axHeightIn + titleSpaceIn;

fig = figure('Visible', 'off', 'Color', 'white', ...
    'Units', 'inches', 'Position', [1, 1, figWidthIn, figHeightIn]);

ax = axes(fig);
ax.Units = 'inches';
ax.Position = [leftMarginIn, bottomMarginIn, axWidthIn, axHeightIn];

imagesc(ax, double(map));
axis(ax, 'image');
ax.XTick = [];
ax.YTick = [];
ax.Box = 'on';
ax.LineWidth = 0.75;

if ~isempty(customCmap)
    colormap(ax, customCmap);
else
    colormap(ax, colormapName);
end

if ~isempty(climits)
    clim(ax, climits);
end

if ~isempty(figureTitle)
    title(ax, figureTitle, 'FontSize', 7, 'FontWeight', 'normal');
end

cb = colorbar(ax);
cb.Label.String = unitLabel;
cb.Label.FontSize = 7;
cb.FontSize = 6;
cb.LineWidth = 0.5;
cb.TickDirection = 'out';

scaleBarUm = NaN;
if isfinite(pixelSize_um) && pixelSize_um > 0
    fieldWidthUm = cols * pixelSize_um;
    scaleBarUm = localNiceScale(fieldWidthUm);
    if isfinite(scaleBarUm)
        barPx = scaleBarUm / pixelSize_um;
        if barPx > cols * 0.85
            scaleBarUm = localNiceScale(fieldWidthUm * 0.4);
            barPx = scaleBarUm / pixelSize_um;
        end

        marginPx = cols * 0.06;
        yPx = rows - rows * 0.10;
        hold(ax, 'on');
        plot(ax, [marginPx, marginPx + barPx], [yPx, yPx], '-', ...
            'Color', 'white', 'LineWidth', 3.2);
        plot(ax, [marginPx, marginPx + barPx], [yPx, yPx], '-', ...
            'Color', 'black', 'LineWidth', 1.3);
        text(ax, marginPx + barPx / 2, yPx - rows * 0.05, ...
            sprintf('%g um', scaleBarUm), 'Color', 'black', ...
            'FontSize', 6.5, 'HorizontalAlignment', 'center', ...
            'VerticalAlignment', 'middle', 'FontWeight', 'bold', ...
            'BackgroundColor', 'white', 'Margin', 0.6);
        hold(ax, 'off');
        summary.scaleBarUm = scaleBarUm;
    end
end

set(fig, 'PaperUnits', 'inches');
set(fig, 'PaperPosition', [0, 0, figWidthIn, figHeightIn]);

[~, ~, ext] = fileparts(fullpath);
ext = lower(ext);

try
    switch ext
        case '.png'
            print(fig, fullpath, '-dpng', sprintf('-r%d', dpi));
        case '.tif'
            print(fig, fullpath, '-dtiff', sprintf('-r%d', dpi));
        case '.tiff'
            print(fig, fullpath, '-dtiff', sprintf('-r%d', dpi));
        case '.pdf'
            print(fig, fullpath, '-dpdf', '-vector');
        case '.eps'
            print(fig, fullpath, '-depsc', '-vector');
        case '.svg'
            print(fig, fullpath, '-dsvg', '-vector');
        otherwise
            print(fig, fullpath, '-dpng', sprintf('-r%d', dpi));
    end
    summary.ok = true;
catch ME
    close(fig);
    rethrow(ME);
end

close(fig);

fileInfo = dir(fullpath);
if ~isempty(fileInfo)
    summary.bytes = fileInfo.bytes;
end
end

function value = localNiceScale(fieldWidth)
candidates = [1, 2, 5, 10, 20, 50, 100, 200, 500, 1000, ...
    2000, 5000, 10000, 20000, 50000, 100000];
target = fieldWidth * 0.22;

value = candidates(1);
bestDiff = abs(candidates(1) - target);
for k = 2:numel(candidates)
    d = abs(candidates(k) - target);
    if d < bestDiff
        bestDiff = d;
        value = candidates(k);
    end
end
end
