function saveROIAsTiff(ax, fig)
warnState = warning('off', 'MATLAB:imagesci:tiffmexutils:libtiffWarning');
cleanupObj = onCleanup(@() warning(warnState));
appData = guidata(fig);

if ~isfield(appData, 'roiPoints') || size(appData.roiPoints, 1) ~= 2
    uialert(fig, 'Please select an ROI first', 'No ROI Selected');
    return;
end

point1 = appData.roiPoints(1, :);
point2 = appData.roiPoints(2, :);
rowStart = min(point1(1), point2(1));
rowEnd = max(point1(1), point2(1));
colStart = min(point1(2), point2(2));
colEnd = max(point1(2), point2(2));

roiRows = rowEnd - rowStart + 1;
roiCols = colEnd - colStart + 1;

if ~isfield(appData.simulationData, 'totalSpectra') || isempty(appData.simulationData.totalSpectra)
    uialert(fig, 'No spectral data available', 'Data Error');
    return;
end

isImportedTiff = isfield(appData.simulationData, 'isImportedTiff') && ...
    appData.simulationData.isImportedTiff;

if isImportedTiff
    if isfield(appData.simulationData, 'tiffInfo') && ~isempty(appData.simulationData.tiffInfo)
        tiffInfo = appData.simulationData.tiffInfo;
        if isfield(tiffInfo(1), 'XResolution') && ~isempty(tiffInfo(1).XResolution)
            xResInch = tiffInfo(1).XResolution;
            yResInch = tiffInfo(1).YResolution;

            if isfield(tiffInfo(1), 'ResolutionUnit') && ...
                    strcmpi(tiffInfo(1).ResolutionUnit, 'Centimeter')
                xResInch = xResInch * 2.54;
                yResInch = yResInch * 2.54;
            end

            pixelSizeX_um = 1 / xResInch * 25400;
            pixelSizeY_um = 1 / yResInch * 25400;
        else
            pixelSizeX_um = 0.024132355839844;
            pixelSizeY_um = 0.024132355839844;
        end
    else
        pixelSizeX_um = 0.024132355839844;
        pixelSizeY_um = 0.024132355839844;
    end

    spectralRows = appData.simulationData.spectralRows;
    spectralCols = appData.simulationData.spectralCols;
else
    pixelSizeX_um = 0.024132355839844;
    pixelSizeY_um = 0.024132355839844;

    if isfield(appData.simulationData, 'spectralRows') && isfield(appData.simulationData, 'spectralCols')
        spectralRows = appData.simulationData.spectralRows;
        spectralCols = appData.simulationData.spectralCols;
    else
        spectralRows = size(appData.simulationData.totalSpectra, 1);
        spectralCols = size(appData.simulationData.totalSpectra, 2);
    end
end

minSlider = findobj(fig, 'Tag', 'minWavelengthSlider');
maxSlider = findobj(fig, 'Tag', 'maxWavelengthSlider');
if ~isempty(minSlider) && ~isempty(maxSlider)
    wavelengthRange = [minSlider.Value, maxSlider.Value];
else
    wavelengthRange = [400, 600];
end

roiSpectraData = cell(roiRows, roiCols);
nWavelengths = 0;
wavelengthAxis = [];

for i = 1:roiRows
    for j = 1:roiCols
        orig_i = rowStart + i - 1;
        orig_j = colStart + j - 1;

        if orig_i <= size(appData.simulationData.totalSpectra, 1) && ...
                orig_j <= size(appData.simulationData.totalSpectra, 2)
            spectrum = appData.simulationData.totalSpectra{orig_i, orig_j};
            roiSpectraData{i, j} = spectrum;

            if ~isempty(spectrum) && nWavelengths == 0
                nWavelengths = size(spectrum, 1);
                wavelengthAxis = spectrum(:, 1);
            end
        else
            roiSpectraData{i, j} = [];
        end
    end
end

if nWavelengths == 0
    errordlg('No valid spectral data found in ROI', 'Error');
    return;
end

roiIntensityMap = zeros(roiRows, roiCols);
for i = 1:roiRows
    for j = 1:roiCols
        spectrum = roiSpectraData{i, j};
        if ~isempty(spectrum)
            inBand = spectrum(:, 1) >= wavelengthRange(1) & ...
                spectrum(:, 1) <= wavelengthRange(2);
            bandIntensity = sum(spectrum(inBand, 2));
            roiIntensityMap(i, j) = bandIntensity;
        end
    end
end

[filename, pathname] = uiputfile({'*.tif;*.tiff', 'TIFF Files (*.tif, *.tiff)'}, 'Save ROI as TIFF');
if isequal(filename, 0) || isequal(pathname, 0)
    return;
end

[~, name, ext] = fileparts(filename);
if ~strcmpi(ext, '.tif') && ~strcmpi(ext, '.tiff')
    filename = [name '.tif'];
end

fullpath = fullfile(pathname, filename);

try
    currentDate = datestr(now, 'yyyy-mm-ddTHH:MM:SS');
    extraSettingsStr = ['{"SEM E-beam full": {"accelVoltage": 4000.0, "blanker": true, ' ...
        '"dwellTime": 1.02e-05, "external": true, "horizontalFoV": ' ...
        num2str(roiCols * pixelSizeX_um * 1e-6) ', ' ...
        '"magnification": 22337.748688007505, "pixelSize": [' ...
        num2str(pixelSizeX_um * 1e-6) ', ' num2str(pixelSizeY_um * 1e-6) '], ' ...
        '"power": 1, "probeCurrent": 8.9e-11, "resolution": [' ...
        num2str(roiCols) ', ' num2str(roiRows) '], "rotation": 0.0, ' ...
        '"scale": [8, 8], "translation": [0, 0]}, ' ...
        '"Optical Path Properties": {"focusDistance": 0.0005, "holeDiameter": 0.0006, ' ...
        '"magnification": 0.35, "numericalAperture": 0.2, "parabolaF": 0.0025, ' ...
        '"polePosition": [1641, 971], "refractiveIndex": 1.0, ' ...
        '"rotation": 4.712388980384587, ' ...
        '"xMax": 0.01325}, ' ...
        '"Spectrometer": {"exposureTime": 0.2, "binning": [1, 255], "resolution": [' ...
        num2str(nWavelengths) ', 1]}}'];

    omeXML = ['<?xml version="1.0" encoding="UTF-8"?>' ...
        '<OME xmlns="http://www.openmicroscopy.org/Schemas/OME/2012-06" ' ...
        'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" ' ...
        'xsi:schemaLocation="http://www.openmicroscopy.org/Schemas/OME/2012-06 ' ...
        'http://www.openmicroscopy.org/Schemas/OME/2012-06/ome.xsd">' ...
        '<Instrument ID="Instrument:0">' ...
        '<Microscope Manufacturer="Delmic" Model="SPARC" />' ...
        '<Detector ID="Detector:1" Model="pcie-6251" />' ...
        '<Objective CalibratedMagnification="22337.748688007504825" ID="Objective:1" />' ...
        '<Detector ID="Detector:2" Model="pcie-6251" />' ...
        '<Objective CalibratedMagnification="22337.748688007504825" ID="Objective:2" />' ...
        '<Detector ID="Detector:3" Model="Andor Newton DU920P_BU2 (s/n: 26340)" />' ...
        '<Objective CalibratedMagnification="0.350000000000000" ID="Objective:3" ' ...
        'Model="Optical Path Properties" />' ...
        '</Instrument>' ...
        '<Image ID="Image:0" Name="Composited image preview">' ...
        '<AcquisitionDate>' currentDate '</AcquisitionDate>' ...
        '<Transform A00="1.000000000000000" A01="0.000000000000000" A02="0.000000000000000" ' ...
        'A10="0.000000000000000" A11="1.000000000000000" A12="0.000000000000000" />' ...
        '<Pixels DimensionOrder="CXYZT" ID="Pixels:0" ' ...
        'PhysicalSizeX="' num2str(pixelSizeX_um) '" ' ...
        'PhysicalSizeY="' num2str(pixelSizeY_um) '" ' ...
        'SizeC="3" SizeT="1" SizeX="' num2str(roiCols) '" ' ...
        'SizeY="' num2str(roiRows) '" SizeZ="1" Type="uint8">' ...
        '<Channel ID="Channel:0:0" Name="Composited image preview" SamplesPerPixel="1" />' ...
        '<TiffData FirstC="0" FirstT="0" FirstZ="0" IFD="0" PlaneCount="1" />' ...
        '<Plane PositionX="0" PositionY="0" TheC="0" TheT="0" TheZ="0" />' ...
        '</Pixels>' ...
        '</Image>' ...
        '<Image ID="Image:1" Name="Secondary electrons survey">' ...
        '<AcquisitionDate>' currentDate '</AcquisitionDate>' ...
        '<ObjectiveSettings ID="Objective:1" />' ...
        '<ExtraSettings>' extraSettingsStr '</ExtraSettings>' ...
        '<Pixels DimensionOrder="XYZTC" ID="Pixels:1" ' ...
        'PhysicalSizeX="' num2str(pixelSizeX_um) '" ' ...
        'PhysicalSizeY="' num2str(pixelSizeY_um) '" ' ...
        'SizeC="1" SizeT="1" SizeX="' num2str(roiCols) '" ' ...
        'SizeY="' num2str(roiRows) '" SizeZ="1" Type="uint16">' ...
        '<Channel ID="Channel:1:0" Name="Secondary electrons survey" />' ...
        '<TiffData FirstC="0" FirstT="0" FirstZ="0" IFD="1" PlaneCount="1" />' ...
        '<Plane ExposureTime="0.000010200000000" IntegrationCount="12" ' ...
        'PositionX="0" PositionY="0" TheC="0" TheT="0" TheZ="0" />' ...
        '</Pixels>' ...
        '</Image>' ...
        '<Image ID="Image:2" Name="Secondary electrons concurrent">' ...
        '<AcquisitionDate>' currentDate '</AcquisitionDate>' ...
        '<ObjectiveSettings ID="Objective:2" />' ...
        '<ExtraSettings>' extraSettingsStr '</ExtraSettings>' ...
        '<Pixels DimensionOrder="XYZTC" ID="Pixels:2" ' ...
        'PhysicalSizeX="' num2str(pixelSizeX_um) '" ' ...
        'PhysicalSizeY="' num2str(pixelSizeY_um) '" ' ...
        'SizeC="1" SizeT="1" SizeX="' num2str(roiCols) '" ' ...
        'SizeY="' num2str(roiRows) '" SizeZ="' num2str(nWavelengths) '" Type="uint16">' ...
        '<Channel ID="Channel:2:0" Name="Spectrum with Spectrometer" ' ...
        'EmissionWavelength="' num2str(mean(wavelengthAxis)) '" />' ...
        '<TiffData FirstC="0" FirstT="0" FirstZ="0" IFD="2" PlaneCount="1" />' ...
        '<Plane ExposureTime="0.2" IntegrationCount="1" ' ...
        'PositionX="0" PositionY="0" TheC="0" TheT="0" TheZ="0" />' ...
        '</Pixels>' ...
        '</Image>' ...
        '</OME>'];

    wavelengthIntensityMaps = zeros(roiRows, roiCols, nWavelengths, 'uint16');

    hWaitbar = waitbar(0, 'Preparing wavelength intensity maps for ROI...');

    for i = 1:roiRows
        for j = 1:roiCols
            spectrum = roiSpectraData{i, j};

            if ~isempty(spectrum) && size(spectrum, 1) == nWavelengths
                intensities = spectrum(:, 2);
                maxIntensity = max(intensities);
                if maxIntensity > 65535
                    scalingFactor = 65535 / maxIntensity;
                    intensities = intensities * scalingFactor;
                    warning('Intensity data exceeds uint16 range, scaled by factor %.6f', ...
                        scalingFactor);
                end
                wavelengthIntensityMaps(i, j, :) = uint16(intensities);
            else
                wavelengthIntensityMaps(i, j, :) = zeros(nWavelengths, 1, 'uint16');
            end
        end
        waitbar(i / roiRows, hWaitbar, sprintf('Processing ROI row %d/%d', i, roiRows));
    end
    close(hWaitbar);

    t = Tiff(fullpath, 'w8');
    tagstruct = struct();
    tagstruct.ImageLength = roiRows;
    tagstruct.ImageWidth = roiCols;
    tagstruct.Photometric = Tiff.Photometric.RGB;
    tagstruct.BitsPerSample = 8;
    tagstruct.SampleFormat = Tiff.SampleFormat.UInt;
    tagstruct.SamplesPerPixel = 3;
    tagstruct.PlanarConfiguration = Tiff.PlanarConfiguration.Chunky;
    tagstruct.Software = 'Odemis 3.2-38-gd05792c6a-dirty';
    tagstruct.ResolutionUnit = Tiff.ResolutionUnit.Inch;
    tagstruct.ImageDescription = omeXML;
    tagstruct.SubFileType = 1;
    tagstruct.Compression = Tiff.Compression.LZW;
    tagstruct.PageName = 'Composited image';
    tagstruct.DateTime = datestr(now, 'yyyy:mm:dd HH:MM:SS');

    t.setTag(tagstruct);
    previewData = roiIntensityMap;
    maxVal = max(previewData(:));
    if maxVal > 0
        previewData = previewData / maxVal * 255;
    end
    previewData = repmat(uint8(previewData), 1, 1, 3);
    t.write(previewData);

    t.writeDirectory();
    tagstruct.SamplesPerPixel = 1;
    tagstruct.BitsPerSample = 16;
    tagstruct.Photometric = Tiff.Photometric.MinIsBlack;
    tagstruct.XResolution = 434290;
    tagstruct.YResolution = 434290;
    tagstruct.ResolutionUnit = Tiff.ResolutionUnit.Centimeter;
    tagstruct.SubFileType = 0;
    tagstruct.Make = 'pcie-6251';
    tagstruct.Model = ['Unknown (driver 3.2-38-gd05792c6a-dirty ' ...
        '(driver ni_pcimio v0.7.76, linux 5.4.0))'];
    tagstruct.PageName = 'Secondary electrons survey';
    tagstruct.XPosition = 99.943140064710590;
    tagstruct.YPosition = 98.646753643830962;
    tagstruct.Software = 'Odemis 3.2-38-gd05792c6a-dirty';
    tagstruct.DateTime = datestr(now, 'yyyy:mm:dd HH:MM:SS');

    t.setTag(tagstruct);

    maxVal = max(roiIntensityMap(:));
    if maxVal > 65535
        scalingFactor = 65535 / maxVal;
        roiIntensityMap16 = roiIntensityMap * scalingFactor;
        warning('Mapping data exceeds uint16 range, scaled by factor %.6f', scalingFactor);
    elseif maxVal == 0
        roiIntensityMap16 = zeros(size(roiIntensityMap));
    else
        roiIntensityMap16 = roiIntensityMap;
    end
    roiIntensityMap16 = uint16(roiIntensityMap16);

    t.write(roiIntensityMap16);

    t.writeDirectory();
    tagstruct.PageName = 'Secondary electrons concurrent';
    t.setTag(tagstruct);
    t.write(roiIntensityMap16);

    hWaitbar = waitbar(0, 'Saving wavelength intensity maps for ROI...');

    tagstruct.XResolution = 500000;
    tagstruct.YResolution = 500000;
    tagstruct.ImageLength = roiRows;
    tagstruct.ImageWidth = roiCols;
    tagstruct.PageName = 'Spectrum with Spectrometer';
    tagstruct.Make = 'Andor Newton DU920P_BU2 (s/n: 26340)';
    tagstruct.Model = ['PCB: 0/0, firmware: 20.24, EPROM: 0/0 ' ...
        '(driver driver: ''0.0.0.0'', SDK: ''2.104.30000.0'')'];
    tagstruct.XPosition = 99.942719122124387;
    tagstruct.YPosition = 98.646638092380442;

    for wlIdx = 1:nWavelengths
        t.writeDirectory();
        wavelengthData = wavelengthIntensityMaps(:, :, wlIdx);

        t.setTag(tagstruct);
        t.write(wavelengthData);

        if mod(wlIdx, 10) == 0
            waitbar(wlIdx / nWavelengths, hWaitbar, ...
                sprintf('Saving wavelength %d/%d', wlIdx, nWavelengths));
        end
    end
    close(hWaitbar);

    t.close();

    msgbox('ROI data saved as Odemis-compatible TIFF file successfully!', 'Success');
catch ME
    if exist('hWaitbar', 'var') && ishandle(hWaitbar)
        close(hWaitbar);
    end
    errordlg(sprintf('Error saving ROI TIFF: %s', ME.message), 'File Error');
end
end
