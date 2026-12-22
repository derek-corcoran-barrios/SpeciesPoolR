# Calculate file-backed range-size rarity

Calculates range-size rarity from named binary raster files using a
bounded tree reduction. At most `chunk_size` species rasters are opened
for one first-level sum, and only partial sums are opened at later
levels.

## Usage

``` r
calc_range_rarity_files(
  paths,
  Weights,
  template,
  filename,
  name = "RangeRarity",
  output = c("density", "cell_contribution"),
  chunk_size = 50L,
  align = c("error", "near"),
  overwrite = TRUE,
  verbose = TRUE
)
```

## Arguments

- paths:

  Named character vector of single-layer binary raster files, normally
  returned by
  [`select_projection_paths()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/select_projection_paths.md).

- Weights:

  Baseline weight table returned by
  [`calc_range_weights_files()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_range_weights_files.md)
  or
  [`calc_range_weights()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_range_weights.md).

- template:

  A
  [`terra::SpatRaster`](https://rspatial.github.io/terra/reference/SpatRaster-class.html)
  or raster file path vector defining the common geometry and
  non-missing output domain.

- filename:

  Output GeoTIFF path.

- name:

  Output raster-layer name. Default `"RangeRarity"`.

- output:

  Either `"density"` or `"cell_contribution"`.

- chunk_size:

  Maximum number of species rasters opened in a first-level reduction.
  Default `50L`.

- align:

  Geometry handling. See
  [`calc_range_weights_files()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_range_weights_files.md).

- overwrite:

  Whether `filename` may be replaced. Default `TRUE`.

- verbose:

  Whether to report reduction progress. Default `TRUE`.

## Value

A file-backed, single-layer
[`terra::SpatRaster`](https://rspatial.github.io/terra/reference/SpatRaster-class.html).

## Details

Baseline weights are matched to files by normalized species name, never
by row position. Supply the same baseline `Weights` for current
conditions and every scenario.

`output = "density"` returns \\\sum_i B\_{ij} / A_i\\. For
kilometre-based weights, `output = "cell_contribution"` multiplies this
value by cell area, so each species contributes a total of one across
its baseline range. On an equal-area cell-count analysis, density and
cell contribution are the same.

## Examples

``` r
r <- terra::rast(nrows = 1, ncols = 2, nlyrs = 3, vals = c(1, 1, 1, 0, 0, 1))
names(r) <- c("A", "B", "C")
paths <- stats::setNames(rep(NA_character_, 3), names(r))
for (i in 1:3) {
  paths[i] <- tempfile(fileext = ".tif")
  terra::writeRaster(terra::subset(r, i), paths[i])
}
out <- tempfile(fileext = ".tif")
w <- calc_range_weights_files(paths, r, unit = "cells", verbose = FALSE)
calc_range_rarity_files(paths, w, r, out, verbose = FALSE)
#> class       : SpatRaster
#> size        : 1, 2, 1  (nrow, ncol, nlyr)
#> resolution  : 180, 180  (x, y)
#> extent      : -180, 180, -90, 90  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (EPSG:4326)
#> source      : file1e7b331c980a.tif
#> varname     : SpeciesPoolR_range_rarity_level_1_1e7b40022e8a
#> name        : RangeRarity
#> min value   :         1.5
#> max value   :         1.5
unlink(c(paths, out))
```
