# odemis-tiff-analyser

A MATLAB App for reading, exploring, analysing and re-exporting **ODEMIS / Delmic SPARC** cathodoluminescence (CL) spectral TIFF files.

A step-by-step walkthrough in Chinese lives in [USAGE.md](USAGE.md) (启动、标准流程、每个功能、常见坑).

**Verified round-trip with Odemis Viewer 3.4.1**: files exported by this app open in Odemis Viewer and are parsed by the official ODEMIS OME-TIFF reader logic. The exported four-image OME-XML, IFD mapping, per-page resolution, physical pixel size, instrument block and ``ExtraSettings` are reproduced page-for-page from the source acquisition.

ODEMIS writes CL acquisitions as multi-page OME-TIFF stacks: a composited preview, a secondary-electron survey image, a concurrent image, and then one page per spectrometer wavelength bin. The wavelength axis is not a regular TIFF tag: it lives in the OME-XML ``ImageDescription` of the first page, one ``EmissionWavelength`` per ``Channel`` of the spectral ``Image``.

## Features

### Display

The top-left panel shows whichever acquisition image you select:

- **Secondary Electrons** - band-integrated spectral projection over the slider range.
- **Band Intensity Map** - the same projection, labelled explicitly.
- **SEM Survey (as acquired)** - the real survey page, at its native resolution.
- **SEM Concurrent** - the concurrent SEM page.
- **Composited Preview** - the 8-bit RGB preview page.

If a file has no SEM or preview page, those entries show "(not available)" instead of failing; importing spectral-only files works.

### Mappings

Thirteen per-pixel mappings, selectable from the **Mapping** dropdown:

| Mode | Quantity | Colormap |
| --- | --- | --- |
| ``intensity`` | Band-integrated counts over the slider range | parula |
| ``peak_wl`` | Peak wavelength | **visible-light RGB (380-780 nm)** |
| ``peak_wl_jet`` | Peak wavelength | jet, full band |
| ``peak_wl_turbo`` | Peak wavelength | turbo, full band |
| ``peak_wl_hsv`` | Peak wavelength | HSV, full band |
| ``fwhm`` | FWHM from half-maximum crossings | parula, full band |
| ``fwhm_gauss`` | FWHM from a Gaussian fit | parula, full band |
| ``fwhm_lorentz`` | FWHM from a Lorentzian fit | parula, full band |
| ``peak_intensity`` | Peak intensity | parula, full band |
| ``centroid`` | Spectral centroid | turbo, full band |
| ``band_ratio`` | Ratio of two wavelength bands | parula |
| ``integrated_top`` | Integrated counts | parula, full band |
| ``fit_rsquare`` | Gaussian fit R-squared | parula, 0-1 |

The visible-light colormap is a physically based wavelength-to-RGB conversion, preserved from the original implementation. Every other mapping covers the full wavelength range of the file and is coloured with a standard colormap.

#### Out-of-range wavelengths in the visible-light mode

The visible-light colormap only maps 380-780 nm. Samples whose peak wavelength falls outside that window are **clamped to the visible band for colour, but marked explicitly rather than silently flattened**:

- The colormap is extended with an **UV end band** (black to magenta, 16 levels) below 380 nm and an **IR end band** (dark red to brown, 16 levels) above 780 nm, so UV and IR pixels are visually distinct from the visible band instead of collapsing onto its first or last colour.
- Within each end band the colour still ramps with wavelength, so two different UV peaks (for example 296 nm and 379 nm) render as two different colours instead of one.
- The plot title reports the count, e.g. ``Peak Wavelength | out of 380-780 nm: 3 UV px``.
- The status bar reports the count and the actual out-of-range span, e.g. ``Visible 380-780 nm | out of range: UV 3 px (296-380 nm, dark purple band)``.
- The colourbar grows a ``UV`` and/or ``IR`` tick only when such pixels exist; when every pixel is inside the visible band the ticks are plain wavelengths.

``wavelength2rgb`` itself clamps to [380, 780], so it can no longer return black for out-of-band input (black is reserved for the no-signal level).

A **Smoothing** dropdown (none / 5 / 9 / 15 / 25 points, Hann window) applies before per-pixel fitting.

### Spectral fitting and denoising

Per-pixel and ROI spectra can be fitted with either a single peak or a **multi-peak superposition**:

- ``fitMultiPeakSpectrum` decomposes a spectrum into up to N Gaussian or Lorentzian components using matching-pursuit initialisation followed by a joint separable least-squares refinement. Amplitude and baseline are solved analytically for a given set of centres and widths, so only 2N bounded parameters are searched.
- Peak count is selected automatically by trying N-1, N and N+1 and maximising R-squared with a small complexity penalty.
- Each component reports centre, FWHM, amplitude and integrated area.
- The ROI average spectrum window overlays the multi-peak model and each individual component.

Denoising options (applied to a working copy, the original data is kept):

- **Savitzky-Golay** 11 or 21 points, cubic order, implemented directly so no Signal Processing Toolbox is required.
- **PCA** with 4, 8 or 16 components, decomposing the cube across the spectral axis and reconstructing from the leading components. Reports the explained variance.

### Excitation and temperature dependence

The **Trend / Fit Panel** accumulates ROI measurements (excitation value, peak wavelength, FWHM, peak energy) and fits:

- **Varshni** ``E(T) = E0 - alpha*T^2/(T+beta)`` for peak energy versus temperature.
- **Arrhenius** ``I(T) = I0 / (1 + C*exp(-Ea/kT))`` for intensity quenching, reporting the activation energy in eV.
- **Linear**, **quadratic** and **power-law** trends for peak energy versus acceleration voltage.

All three have been verified against synthetic data with known parameters: Varshni recovers E0, alpha and beta exactly; Arrhenius recovers Ea and C exactly.

### Export formats

- **Spectral cube**: ``.mat` (v7.3, so cubes above 2 GB work) or ``.h5` / ``.hdf5`` with ``/cube``, ``/wavelengths_nm`` and attributes carrying the pixel size and source path. Suitable for Python (h5py) or MATLAB ML pipelines.
- **Publication figure**: ``exportPublicationFigure`` renders at 600 dpi (PNG/TIFF) or as vector (PDF/EPS) with a true physical **scale bar** derived from the acquisition pixel size, tight margins and no UI chrome.
### Analysis

- **Line scan**: click two points on the mapping image. Produces the intensity profile along the line, peak-wavelength and centroid traces, and a spectral waterfall, all in physical distance (nm) using the acquisition pixel size.
- **ROI average spectrum**: mean, median, +/-1 sigma band over the selected ROI, with Gaussian fit overlay, peak list, centroid and FWHM. Values above the plot are reported as text.
- **Export report**: a multi-sheet XLSX workbook with Summary, ROIAverageSpectrum, ROIMetrics, DetectedPeaks, LineScan and Mapping sheets.
- **Peak detection** uses a local-maximum search with lookahead and a relative height threshold.
- **Spectral fitting** uses separable least squares: amplitude and baseline are solved analytically for a given centre and width, leaving a bounded two-parameter search. Gaussian and Lorentzian models are both supported, with R-squared reported.

### Export

- PNG / JPG / FIG / MAT / XLSX / PDF / EPS / SVG for any axis, plus Excel export of spectrum curves.
- **Round-trip OME-TIFF**: writes the selected ROI (or the whole frame) with the same four-image layout ODEMIS produces, preserving the instrument block, per-image ``ExtraSettings``, per-page resolution, detector Make/Model tags, stage position and acquisition date.

## ODEMIS feature coverage

| ODEMIS capability | This app |
| --- | --- |
| Read CL spectral OME-TIFF, per-channel wavelength axis | yes |
| Band-pass intensity projection | yes |
| Point spectrum from the map | yes |
| Line spectrum / line scan | yes |
| ROI average spectrum | yes |
| Peak wavelength, peak intensity maps | yes |
| FWHM maps (half-max, Gaussian, Lorentzian) | yes |
| Spectral centroid map | yes |
| Peak detection | yes |
| Export OME-TIFF reopenable by ODEMIS | yes, verified with Odemis Viewer 3.4.1 |
| Instrument control, live acquisition, stage moves | not applicable (offline analysis) |
| AR/angle-resolved and temporal modes | not applicable (this app targets the CL spectral stack) |

## Requirements

- MATLAB **R2020b or newer**. Developed and verified on **R2025b**.
- Image Processing Toolbox (``imfinfo``, ``imread``, ``imresize``, ``im2uint8``).
- Statistics and Machine Learning Toolbox (``prctile``).

The OME-XML reader is self-contained and does not require the Bioinformatics Toolbox.

## Quick start

```matlab
addpath('path/to/odemis-tiff-analyser')
Odemis_Tiff_Analyser
```

1. **ImportTIFF** and select an ODEMIS CL TIFF. The band sliders rescale to the file wavelength range.
2. Pick a **Display Mode** for the left panel.
3. Drag **Min WL / Max WL** to set the integration band.
4. **Select ROI**, then click two corners on the mapping image.
5. Choose a **Mapping** mode to analyse inside the ROI.
6. **Line Scan**, **ROI Avg Spectrum**, **Export Report**, **SaveTIFData** as needed.

### Headless use

```matlab
data = odemis.readOdemisTiff("scan.ome.tiff");
data.wavelengths          % per-channel axis, exactly as stored
data.spectralCube         % rows x cols x wavelengths, uint16
data.surveyMap            % real SEM survey page (may be empty)

[map, info] = odemis.computeMappingCube(data, "fwhm_gauss", struct());
profile     = odemis.lineScanProfile(data, [50 10], [50 90], struct());
stats       = odemis.roiAverageSpectrum(data, [40 60], [40 60], struct());

appData.simulationData = data;
result  = odemis.buildRoiResult(appData, 30, 44, 25, 42, [400 600]);
summary = odemis.writeOdemisTiff("roi.ome.tiff", result);
```

## Acquisition modes

Two ODEMIS acquisition layouts are supported.

**Spectral stack** (standard CL mapping): one ``Image`` element with ``SizeC`` spectral channels, one ``EmissionWavelength`` per channel, pages named ``Spectrum with Spectrometer`` or ``Spectrum with Integrated Spectrometer``. The wavelength axis is read directly from the metadata.

**Angle-resolved** (AR-CL): pages named ``Angle-resolved``, each frame a 2D angular image. Verified behaviour on real AR data:

- AR frames are recognised as the spectral dimension, so the spatial axes are treated as the angular axes.
- AR files in this dataset carry **no wavelength calibration**: ``Instrument/Spectrograph/@wavelength`` is ``0.0`` and there are no ``EmissionWavelength`` channels. The app therefore uses the **spectral channel index** (1..N) as the axis and says so explicitly, rather than inventing a 400-800 nm range.
- Peak maps are relabelled **Peak Channel** and coloured with a non-wavelength colormap, because a visible-light colormap would falsely imply calibrated wavelengths.
- The status bar appends ``angle-resolved dataset`` and ``spectral axis uncalibrated (channel index)``.
- Line-scan distance is labelled in angle units, and publication figures omit the micrometre scale bar (the stored pixel size is an angle scale, not a physical length).
- Energy and wavelength values must be calibrated externally before any quantitative use.

Imaging-only CL files (pages such as ``CL intensity`` with no spectral dimension) are still rejected with a clear error instead of being forced into a spectral model.

## Large datasets

Cube size is checked before allocation. When a cube would exceed the working budget (35% of free memory, capped at 2.5 GB), the reader automatically subsamples:

- the spectral axis by taking every N-th frame, then
- the spatial axes by integer decimation if still too large.

The reduction is reported as a warning, and ``data.subsampled``, ``data.wavelengthStride``, ``data.spatialScale`` and ``data.frameIndices`` record exactly what was kept, so quantitative results can be interpreted against the reduced grid.

Measured on this dataset:

| File | Pages | Cube | Result |
| --- | --- | --- | --- |
| CL 10kV hole255nm | 2565 | 4x4x2560 | full read, 7 s |
| 4.2kV | 1027 | 100x100x1024 | full read, 2.5 s |
| spec-30kV | 2052 | 66x13x2048 | full read, 6 s |
| AR AlGaN side view | 1753 | 1080x1100x725 | full read, 73 s |
| AR AlGaN MQW 6kV | 2159 | 1080x1100x2156 | 4.77 GB, auto-subsampled to 1078 frames, 158 s |
| AR AlGaN N layer | 2017 | 1080x1100x2014 | 4.46 GB, auto-subsampled to 1007 frames, 140 s |
## OME-TIFF layout

| Index | Page name | Content |
| --- | --- | --- |
| 0 | ``Composited image`` | 8-bit RGB preview, ``SubFileType=1`` |
| 1 | ``Secondary electrons survey`` | 16-bit SEM survey map |
| 2 | ``Secondary electrons concurrent`` | 16-bit concurrent map |
| 3..N+2 | ``Spectrum with Spectrometer`` | one page per wavelength bin |

Each image keeps its own resolution. In the reference acquisition the preview and survey pages are 512x384 at 13.63 nm/px while the concurrent and spectral pages are 100x100 at 20 nm/px; the writer preserves that instead of flattening everything to one grid. The OME-XML is written only into page 0 ``ImageDescription``, with ``TiffData`` ``IFD`` indices contiguous from 0, exactly as ODEMIS does.

### Wavelength axis recovery

Primary source: one ``EmissionWavelength`` per spectral ``Channel``, sorted ascending. This preserves non-uniform bin spacing. Fallbacks, used only if the channel count does not match the number of spectral pages:

1. ``Instrument/Spectrograph/@wavelength`` in the OME-XML.
2. Regex fallbacks over the raw ``ImageDescription``.
3. TIFF ``UnknownTags`` containing ``wave``.
4. A start-end nm range literal in the XML.
5. A default 400-800 nm axis of the correct length, with a warning.

## Project layout

```
odemis-tiff-analyser/
|-- Odemis_Tiff_Analyser.m        entry point, builds the UI
|-- +odemis/
|   |-- readOdemisTiff.m          import: pages, cube, wavelength axis, SEM layers, metadata
|   |-- writeOdemisTiff.m         OME-TIFF writer reproducing the source layout
|   |-- buildOmeXml.m             OME-XML generator (4 images, N spectral channels)
|   |-- buildRoiResult.m          ROI -> export payload
|   |-- locateSpectralPages.m     page classification by PageName
|   |-- parseChannelWavelengths.m per-channel EmissionWavelength extraction
|   |-- parseOmeMetadata.m        instrument block, per-image ExtraSettings, positions
|   |-- computeMappingCube.m      dispatcher for the 13 mapping modes
|   |-- applyMappingMode.m        render a mapping into the ROI axes
|   |-- applyMappingColormap.m    colormap selection per mode
|   |-- mappingModes.m            mode registry
|   |-- displayModes.m            display-mode registry
|   |-- renderLeftMap.m           top-left panel renderer
|   |-- prepareDisplayMap.m       contrast preparation (scalar and RGB)
|   |-- computePeakWavelengthMap.m, computePeakIntensityMap.m
|   |-- computeCentroidMap.m, computeIntegratedMap.m
|   |-- halfMaxWidth.m            FWHM from half-maximum crossings
|   |-- nonlinearSpectrumFit.m    separable least-squares Gaussian/Lorentzian fit
|   |-- fitGaussianPeak.m, fitLorentzianPeak.m   log-linear estimators
|   |-- smoothSpectrum.m          Hann-window smoothing
|   |-- detectSpectrumPeaks.m     local-maximum peak search
|   |-- estimateBaseline.m        edge-percentile baseline
|   |-- lineScanProfile.m         line scan along two points
|   |-- roiAverageSpectrum.m      ROI statistics
|   |-- computeRoiStats.m         ROI selection -> statistics
|   |-- showLineScanFigure.m, showRoiAverageSpectrum.m   result windows
|   |-- startLineScan.m, lineScanClick.m, runLineScan.m   line-scan interaction
|   |-- exportAnalysisReport.m    multi-sheet XLSX report
|   |-- cropSemLayer.m, cropPreviewImage.m   resolution-preserving ROI crops
|   |-- cubeToSpectra.m, scaleToUint16.m, safeClim.m, currentBand.m
|   |-- updateDisplays.m, updateTotalDisplaysOnly.m, updateROIMappingDisplay.m
|   |-- processROI.m, updateROISpectrum.m, updateROISpectrumFromPoint.m
|   |-- selectPixel.m, selectPixelROI.m, selectROICallback.m, selectROIPoint.m
|   |-- calculateFWHM.m, calculatePeakWavelength.m, calculatePeakIntensity.m
|   |-- onMappingModeChanged.m, onDisplayModeChanged.m, onBandChanged.m, onSmoothChanged.m
|   |-- showOriginalROIMapping.m, createVisibleLightColormap.m, wavelength2rgb.m
|   |-- createVisualizationControls.m, createAxisWithControls.m
|   |-- importTiffCallback.m, saveROIAsTiff.m, saveAxesData.m, saveSpectrumToExcel.m
|   |-- analyzeTiffStructure.m, parseOmeXmlForWavelength.m
|   |-- tryAlternativeWavelengthSources.m, xml2struct.m, parseChildNodes.m
|   |-- makeStructFromNode.m, parseAttributes.m
|-- LICENSE
|-- README.md
```

## Notes and limitations

- TIFF rational tags (XPosition / YPosition) cannot hold negative values, while OME ``Plane/@PositionX`` is a signed metre coordinate. The writer stores the absolute value in the TIFF tag and the signed value in the OME-XML, matching the source file.
- The writer emits OME-XML only on page 0. Repeating it on every page inflates an 11.6 MB file to roughly 551 MB, and OME readers only consult the first IFD.
- Fitting is per-pixel and costs roughly 0.35 ms per pixel, so an ``fwhm_gauss`` map over a 100x100 ROI takes about 35 s. The half-maximum ``fwhm`` mode is far cheaper.
- Fitted widths are bounded to the file wavelength span; pixels whose peak is degenerate fall back to zero rather than reporting an unphysical width.
- Values above the ``uint16`` range are scaled down on export and reported in the summary warnings.
- When exporting an ROI, ``PhysicalSizeX/Y`` keeps the real pixel size of each acquisition layer rather than being recomputed from the ROI extent.

## License

MIT. See [LICENSE](LICENSE).
