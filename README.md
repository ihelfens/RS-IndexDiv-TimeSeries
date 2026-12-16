# Index-based diversity dynamics from Sentinel-2 time series
MATLAB 2026a code used to calculate the index-based diversity metrics richness and divergence from weekly Sentinel-2 composites. Uses Image Processing, Mapping, and Statistics Toolboxes. 
The methods are described in Helfenstein et al. (in review). Preprint available at: https://doi.org/10.32942/X2T96F
 
## Files
* `calc_diversity_maps.m`: Main script. One file per composite is written to `results/`.
* `functions/`: includes functions called by the main calc_diversity_maps.
* `data/composites.csv`: Weekly composites of the growing seasons with date/week number, band in the original files, use in the analysis (0 = excluded), and the composites assigned to start of season, peak greenness, or end of season.
* `data/forest_mask.tif`: Refined 5-year static forest mask (EPSG:3035).
* `data/force_tsi/`: FORCE parameter files and tile lists. The Level-2 and coregistration files are from Koch et al. (2024). The settings of the time series analysis `TSA_X0058_Y0062.prm` were adapted for this study. Place the generated TSI files here. Files in processing order:
  * `landsat_tiles.txt`: Landsat tiles covering Switzerland.
  * `landsat_level2.prm`: Level-2 processing of Landsat images.
  * `landsat_base_tsa.prm`: Landsat near-infrared base image for coregistering the Sentinel-2 images.
  * `sentinel-2_tiles.txt`: Sentinel-2 tiles covering Switzerland.
  * `sentinel_level2.prm`: Level-2 processing of the Sentinel-2 images, including coregistration to Landsat base image.
  * `TSA_X0058_Y0062.prm`: Time series analysis (NDVI, CIre, CCI, NDMI) for tile X0058_Y0062 [2017–2021].
 
 ## Usage
1. Obtain the FORCE-processed Sentinel-2 data of Koch et al. (2024), or process them with the Level-2 parameter files in `data/force_tsi/`.
2. Run the FORCE time series analysis with `TSA_X0058_Y0062.prm` and place the generated TSI files in `data/force_tsi/`.
3. Set the MATLAB working directory to the repository folder and run `calc_diversity_maps.m`.

## Contributions
Contains modified Copernicus Sentinel data [2017-2021] and Open Government Data provided by the canton of Zurich.

## License
Code: MIT License (see `LICENSE`).