# Calculate baseline range-size weights from raster files

Reads one binary species raster at a time and calculates its baseline
range size inside a common comparison domain. This avoids constructing a
complete cells-by-species raster stack.

## Usage

``` r
calc_range_weights_files(
  paths,
  template,
  unit = c("km2", "cells"),
  align = c("error", "near"),
  verbose = TRUE
)
```

## Arguments

- paths:

  Named character vector of single-layer binary raster files. Names must
  be species names. The named vector returned by
  [`select_projection_paths()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/select_projection_paths.md)
  is suitable.

- template:

  A
  [`terra::SpatRaster`](https://rspatial.github.io/terra/reference/SpatRaster-class.html)
  or raster file path vector defining the common output geometry and
  valid domain. A cell is included only when every template layer is
  non-missing.

- unit:

  Range-size unit: `"km2"` (recommended for longitude/latitude rasters)
  or `"cells"` for an equal-area grid.

- align:

  Geometry handling. `"error"` requires every binary raster to match
  `template`. `"near"` aligns mismatched binary rasters to the template
  with nearest-neighbour resampling.

- verbose:

  Whether to report progress. Default `TRUE`.

## Value

A data frame containing `species`, `range_size`, `weight`, `range_unit`,
and `binary_path`. A species with no occupied baseline cells receives
weight zero.

## Details

Range sizes should normally be calculated once from current-condition
projections and reused unchanged for all scenarios. With `unit = "km2"`,
the range size of species \\i\\ is

\$\$A_i = \sum_j B\_{ij} a_j,\$\$

where \\B\_{ij}\\ is binary presence and \\a_j\\ is cell area in square
kilometres. The corresponding weight is \\w_i = 1 / A_i\\.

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
calc_range_weights_files(paths, r, unit = "cells", verbose = FALSE)
#>   species range_size weight range_unit                          binary_path
#> 1       A          2    0.5      cells /tmp/RtmptW2Xqk/file1ec0684a3461.tif
#> 2       B          1    1.0      cells /tmp/RtmptW2Xqk/file1ec033936c6f.tif
#> 3       C          1    1.0      cells /tmp/RtmptW2Xqk/file1ec0637deab7.tif
unlink(c(paths, out))
```
