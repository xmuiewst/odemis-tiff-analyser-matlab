# odemis-tiff-analyser

A MATLAB App for reading, exploring and re-exporting **ODEMIS / Delmic SPARC** cathodoluminescence (CL) spectral TIFF files.

ODEMIS writes CL acquisitions as multi-page OME-TIFF stacks: a composited survey image, a secondary-electron survey map, a concurrent map, and then one page per spectrometer wavelength bin. The wavelength axis is not stored as a regular TIFF tag: it lives in the OME-XML `ImageDescription` of the first page, one `EmissionWavelength` per `Channel` of the spectral `Image`. This project decodes that structure, rebuilds a per-pixel spectrum cube, and writes it back out as an OME-TIFF with the same layout ODEMIS produces.

Verified on a real Delmic SPARC acquisition: 1027 pages, 100x100 spectral sampling, 1024 wavelength bins over 283.04-714.67 nm. Round-trip export reproduces the source structure page-for-page and is parsed by the official ODEMIS OME-TIFF reader logic.

## Features

- **Import** an ODEMIS CL TIFF and reconstruct the full spectral cube `[rows x cols x wavelengths]` with the exact per-channel wavelength axis recovered from OME-XML.
- **Intensity mapping** over a user-selected wavelength band, with percentile contrast stretching. The band sliders rescale to the wavelength range of the imported file.
- **Point spectrum** by clicking any pixel of the intensity map.
- **ROI analysis**: drag a two-point ROI on the mapping image, then quantify.
  - Band intensity map within the ROI.
  - Average ROI spectrum and per-pixel spectrum.
  - **Peak wavelength** map, rendered with a physically-based visible-light colormap.
  - **FWHM** map, with linear interpolation of the half-maximum crossings.
  - **Peak intensity** map.
- **Export**: PNG / JPG / FIG / MAT / XLSX / PDF / EPS / SVG for any axis, plus Excel export of spectrum curves.
- **Round-trip export**: writes the ROI as an OME-TIFF matching the source layout, preserving the instrument block, `ExtraSettings`, per-page resolution, detector tags, stage position and acquisition date.

## Requirements

- MATLAB **R2020b or newer** (the UI is built on `uifigure` and `uigridlayout`; `exportgraphics` and `clim` need R2020a+). Developed and verified on **R2025b**.
- Image Processing Toolbox (`imfinfo`, `imread`, `imresize`, `rgb2gray`).
- Statistics and Machine Learning Toolbox (`prctile`).

No other dependencies. The OME-XML reader is self-contained and does not require the Bioinformatics Toolbox.

## Quick start

```matlab
addpath('path/to/odemis-tiff-analyser')
Odemis_Tiff_Analyser
```

1. Click **ImportTIFF** and select an ODEMIS CL TIFF.
2. Drag the **Min WL** / **Max WL** sliders to choose the integration band.
3. Click **Select ROI**, then click two corners on the intensity map.
4. Switch the ROI map between intensity, **FWHM**, **Peak WL**, **Peak Intensity** and **Original**.
5. **SaveTIFData** writes the ROI as an ODEMIS-compatible OME-TIFF.

### Headless use

The reading and writing layers are plain functions and do not require the GUI:

```matlab
data = odemis.readOdemisTiff("scan.ome.tiff");
data.wavelengths          % 1024x1, exactly as stored per Channel
data.spectralCube         % rows x cols x wavelengths, uint16

appData.simulationData = data;
result = odemis.buildRoiResult(appData, 30, 44, 25, 42, [400 600]);
summary = odemis.writeOdemisTiff("roi.ome.tiff", result);
```

## OME-TIFF layout

The importer locates pages by TIFF `PageName`. The writer reproduces this order:

| Index | Page name | Content |
| --- | --- | --- |
| 0 | `Composited image` | 8-bit RGB preview, `SubFileType=1`, RGB photometric |
| 1 | `Secondary electrons survey` | 16-bit SEM survey map |
| 2 | `Secondary electrons concurrent` | 16-bit concurrent map |
| 3..N+2 | `Spectrum with Spectrometer` | One page per wavelength bin |

The OME-XML is written **only into page 0** `ImageDescription`, exactly as ODEMIS does. It declares four `Image` elements, with `TiffData` `IFD` indices 0, 1, 2 and 3..N+2 mapping contiguously onto the pages, so an OME reader resolves every page to one channel of one image.

### Wavelength axis recovery

Primary source: one `EmissionWavelength` per spectral `Channel`, sorted ascending. This is the only source that yields the true per-bin axis (non-uniform steps are preserved) and it is what ODEMIS itself reads back.

Fallbacks, used only if the channel count does not match the number of spectral pages:

1. `Instrument/Spectrograph/@wavelength` in the OME-XML.
2. Regex fallbacks over the raw `ImageDescription` (including the `"Spectrograph": {"wavelength": ...}` JSON inside `ExtraSettings`).
3. TIFF `UnknownTags` containing `wave`.
4. A start-end nm range literal in the XML.
5. A default 400-800 nm axis of the correct length, with a warning.

## Project layout

```
odemis-tiff-analyser/
|-- Odemis_Tiff_Analyser.m        entry point, builds the UI
|-- +odemis/
|   |-- readOdemisTiff.m          full import: pages, cube, wavelength axis, metadata
|   |-- locateSpectralPages.m     page classification by PageName
|   |-- parseChannelWavelengths.m per-channel EmissionWavelength extraction
|   |-- parseOmeMetadata.m        instrument block, per-image ExtraSettings, positions
|   |-- writeOdemisTiff.m         OME-TIFF writer reproducing the source layout
|   |-- buildOmeXml.m             OME-XML generator (4 images, N spectral channels)
|   |-- buildRoiResult.m          ROI -> export payload
|   |-- cubeToSpectra.m           cube -> per-pixel [wl intensity] cells
|   |-- scaleToUint16.m           safe uint16 conversion
|   |-- importTiffCallback.m      GUI import handler
|   |-- parseOmeXmlForWavelength.m fallback wavelength sources
|   |-- tryAlternativeWavelengthSources.m
|   |-- analyzeTiffStructure.m    PageName / dimension extraction
|   |-- xml2struct.m, parseChildNodes.m, makeStructFromNode.m, parseAttributes.m
|   |-- updateDisplays.m, updateTotalDisplaysOnly.m, updateROIMappingDisplay.m
|   |-- processROI.m, updateROISpectrum.m, updateROISpectrumFromPoint.m
|   |-- selectPixel.m, selectPixelROI.m, selectROICallback.m, selectROIPoint.m
|   |-- calculateFWHM.m, calculatePeakWavelength.m, calculatePeakIntensity.m
|   |-- showOriginalROIMapping.m, createVisibleLightColormap.m, wavelength2rgb.m
|   |-- createVisualizationControls.m, createAxisWithControls.m
|   |-- saveAxesData.m, saveSpectrumToExcel.m, saveROIAsTiff.m
|-- LICENSE
|-- README.md
```

## Notes and limitations

- TIFF rational tags (XPosition / YPosition) cannot hold negative values, while OME `Plane/@PositionX` is a signed metre coordinate. The writer stores the absolute value in the TIFF tag and the signed value in the OME-XML, which is how the source file behaves.
- Per-page resolution is preserved: the survey page keeps its own XResolution (for example 733555 px/cm) and the spectral pages keep theirs (500000 px/cm), so the physical pixel size is not flattened across images.
- The writer emits OME-XML only on page 0. Repeating it on every page inflates a 11.6 MB file to ~551 MB with no benefit, since OME readers only consult the first IFD.
- Values above the `uint16` range are scaled down on export and reported in the summary warnings.
- The preview page is written as 8-bit RGB with contrast normalised to the ROI maximum.
- When exporting an ROI smaller than the acquisition, `PhysicalSizeX/Y` is set to the real pixel size of the acquisition, not recomputed from the ROI extent.

## License

MIT. See [LICENSE](LICENSE).
