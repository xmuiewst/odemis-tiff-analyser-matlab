function [labels, keys] = exportOptions(which)
switch which
    case 'total'
        labels = {'Export: image/data...', 'Export: cropped TIFF...'};
        keys = {'imagedata', 'ometiff'};
    case 'roi'
        labels = {'Export: image/data...', 'Export: cropped TIFF...'};
        keys = {'imagedata', 'ometiff'};
    otherwise
        labels = {'Export: image...', 'Export: Excel...'};
        keys = {'image', 'excel'};
end
end