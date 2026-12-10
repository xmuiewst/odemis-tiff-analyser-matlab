function summary = exportSpectralCube(data, fullpath)
summary = struct('fullpath', fullpath, 'format', '', 'bytes', 0, 'ok', false);

if isempty(data) || ~isfield(data, 'spectralCube')
    error('odemis:noCube', 'No spectral cube to export.');
end

[~, ~, ext] = fileparts(fullpath);
ext = lower(ext);

wavelengths = double(data.wavelengths(:));
cube = data.spectralCube;

switch ext
    case '.h5'
        summary.format = 'HDF5';
        if exist(fullpath, 'file')
            delete(fullpath);
        end
        h5create(fullpath, '/cube', size(cube), 'Datatype', 'uint16');
        h5write(fullpath, '/cube', cube);
        h5create(fullpath, '/wavelengths_nm', size(wavelengths), 'Datatype', 'double');
        h5write(fullpath, '/wavelengths_nm', wavelengths);
        h5writeatt(fullpath, '/', 'source_file', data.fullpath);
        h5writeatt(fullpath, '/cube', 'dimensions', 'rows x cols x wavelength');
        h5writeatt(fullpath, '/cube', 'dtype', 'uint16');
        if isfield(data, 'meta') && isfield(data.meta, 'physicalSizeX') && ...
                numel(data.meta.physicalSizeX) >= 4 && isfinite(data.meta.physicalSizeX(4))
            h5writeatt(fullpath, '/cube', 'pixel_size_um', data.meta.physicalSizeX(4));
        end

    case '.hdf5'
        summary.format = 'HDF5';
        if exist(fullpath, 'file')
            delete(fullpath);
        end
        h5create(fullpath, '/cube', size(cube), 'Datatype', 'uint16');
        h5write(fullpath, '/cube', cube);
        h5create(fullpath, '/wavelengths_nm', size(wavelengths), 'Datatype', 'double');
        h5write(fullpath, '/wavelengths_nm', wavelengths);
        h5writeatt(fullpath, '/', 'source_file', data.fullpath);

    otherwise
        summary.format = 'MAT';
        cubeOut = cube;
        wavelengthsOut = wavelengths;
        pixelSize_um = NaN;
        if isfield(data, 'meta') && isfield(data.meta, 'physicalSizeX') && ...
                numel(data.meta.physicalSizeX) >= 4 && isfinite(data.meta.physicalSizeX(4))
            pixelSize_um = data.meta.physicalSizeX(4);
        end
        sourceFile = '';
        if isfield(data, 'fullpath')
            sourceFile = data.fullpath;
        end
        save(fullpath, 'cubeOut', 'wavelengthsOut', 'pixelSize_um', 'sourceFile', '-v7.3');
end

fileInfo = dir(fullpath);
if ~isempty(fileInfo)
    summary.bytes = fileInfo.bytes;
end
summary.ok = true;
end
