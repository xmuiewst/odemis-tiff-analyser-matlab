function [labels, keys] = exportOptions(which)
switch which
    case 'total'
        labels = {'Export: image/data...', 'Export: ODEMIS OME-TIFF...', 'Export: cropped TIFF...'};
        keys = {'imagedata', 'odemistiff', 'croppedtiff'};
    case 'roi'
        labels = {'Export: image/data...', 'Export: ODEMIS OME-TIFF...', 'Export: cropped TIFF...'};
        keys = {'imagedata', 'odemistiff', 'croppedtiff'};
    otherwise
        labels = {'Export: image...', 'Export: Excel...'};
        keys = {'image', 'excel'};
end
end
