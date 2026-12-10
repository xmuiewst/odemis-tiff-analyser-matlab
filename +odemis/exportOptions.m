function [labels, keys] = exportOptions(which)
switch which
    case {'total', 'roi'}
        labels = {'-- Export --', 'Image or data...', 'ODEMIS OME-TIFF...', 'Cropped TIFF...'};
        keys = {'none', 'imagedata', 'odemistiff', 'croppedtiff'};
    otherwise
        labels = {'-- Export --', 'Image...', 'Excel...'};
        keys = {'none', 'image', 'excel'};
end
end
