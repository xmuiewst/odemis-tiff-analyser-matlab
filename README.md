# odemis-tiff-analyser

A MATLAB App for reading, exploring and re-exporting **ODEMIS / Delmic SPARC** cathodoluminescence (CL) spectral TIFF files.

ODEMIS writes CL acquisitions as multi-page OME-TIFF stacks: a composited survey image, a secondary-electron survey map, a concurrent map, and then one page per spectrometer wavelength bin. The wavelength axis is not stored as a regular TIFF tag: it lives inside the OME-XML `ImageDescription` and inside the JSON blob of the `ExtraSettings` element. This app decodes that structure, rebuilds a per-pixel spectrum cube, and lets you browse it, measure it, and write it back out as an ODEMIS-compatible OME-TIFF.

## Features

- **Import** an ODEMIS CL TIFF and reconstruct the full spectral cube `[rows x cols x wavelengths]` with the wavelength axis recovered from the OME-XML metadata.
- **Intensity mapping** over a user-selected wavelength band, with percentile contrast stretching.
- **Point spectrum** by clicking any pixel of the intensity map.
- **ROI analysis**: drag a two-point ROI on the mapping image, then export or quantify.
  - Band intensity map within the ROI.
  - Average ROI spectrum and per-pixel spectrum.
  - **Peak wavelength** map, rendered with a physically-based visible-light colormap.
  - **FWHM** map, with linear interpolation of the half-maximum crossings.
  - **Peak intensity** map.
- **Export**: PNG / JPG / FIG / MAT / XLSX / PDF / EPS / SVG for any axis, plus Excel export of spectrum curves.
- **Round-trip export**: writes the selected ROI back out as a three-image OME-TIFF (`Composited image preview`, `Secondary electrons survey`, `Secondary electrons concurrent` + one page per wavelength) that ODEMIS can reopen, with `ExtraSettings` and physical pixel size preserved or taken from the source file.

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
3. Click **Select ROI** on the visualization panel, then click two corners on the intensity map.
4. Use the ROI buttons to switch between intensity, **FWHM**, **Peak WL** and **Peak Intensity** mappings.
5. **SaveTIFData** writes the ROI back out as an ODEMIS-compatible OME-TIFF.

## Expected TIFF layout

The importer locates pages by their TIFF `PageName` (falling back to the `<Image Name="...">` attribute of the OME-XML):

| Page name | Content |
| --- | --- |
| `Composited image preview` | 8-bit RGB survey image |
| `Secondary electrons survey` | 16-bit SEM survey map |
| `Secondary electrons concurrent` | 16-bit concurrent map |
| `Spectrum with Spectrometer` | First wavelength bin; the following pages are the remaining bins |

Pages whose dimensions do not match the reference bin are resized automatically; pages that cannot be read are skipped and reported.

### Wavelength axis recovery

The app tries, in order:

1. `Instrument/Spectrograph/@wavelength` in the OME-XML.
2. `Image/Pixels/Channel/@EmissionWavelength`.
3. A set of regex fallbacks over the raw `ImageDescription` (including the `"Spectrograph": {"wavelength": ...}` JSON inside `ExtraSettings`).
4. TIFF `UnknownTags` containing `wave`.
5. A start-end nm range literal in the XML.
6. A default 400-800 nm axis, with a warning.

If the recovered axis length does not match the number of wavelength pages, the app falls through to the next source and finally rebuilds a default axis of the correct length.

## Project layout

```
odemis-tiff-analyser/
|-- Odemis_Tiff_Analyser.m        entry point, builds the UI
|-- +odemis/                      package: all implementation modules
|   |-- createVisualizationControls.m
|   |-- createAxisWithControls.m
|   |-- importTiffCallback.m
|   |-- analyzeTiffStructure.m
|   |-- parseOmeXmlForWavelength.m
|   |-- tryAlternativeWavelengthSources.m
|   |-- xml2struct.m
|   |-- parseChildNodes.m
|   |-- makeStructFromNode.m
|   |-- parseAttributes.m
|   |-- updateDisplays.m
|   |-- updateTotalDisplaysOnly.m
|   |-- processROI.m
|   |-- updateROISpectrum.m
|   |-- updateROISpectrumFromPoint.m
|   |-- updateROIMappingDisplay.m
|   |-- selectPixel.m
|   |-- selectPixelROI.m
|   |-- selectROICallback.m
|   |-- selectROIPoint.m
|   |-- calculateFWHM.m
|   |-- calculatePeakWavelength.m
|   |-- calculatePeakIntensity.m
|   |-- showOriginalROIMapping.m
|   |-- createVisibleLightColormap.m
|   |-- wavelength2rgb.m
|   |-- saveAxesData.m
|   |-- saveSpectrumToExcel.m
|   |-- saveROIAsTiff.m
|-- LICENSE
|-- README.md
```

All implementation functions live in the `odemis` package namespace, so the project adds a single entry point to your MATLAB path.

## Notes and limitations

- The exported OME-TIFF reproduces the instrument block of a Delmic SPARC acquisition (detector models, magnification, optical path properties). If your system differs, edit the `ExtraSettings` string in `+odemis/saveROIAsTiff.m`.
- Values above the `uint16` range are scaled down on export with a warning.
- The preview page is written as 8-bit RGB with contrast normalised to the ROI maximum, matching what ODEMIS expects for a composited preview.
- Wavelength samples are assumed uniformly spaced over the recovered range; per-bin wavelength vectors are not available in the ODEMIS metadata.

## License

MIT. See [LICENSE](LICENSE).
