# Sum many binary raster files with bounded memory

Reduces binary species projections as a tree of partial sums instead of
opening the full species stack. At most `chunk_size` rasters are opened
for one intermediate sum. The final result is masked to the common
non-missing predictor domain.

## Usage

``` r
sum_binary_files_tree(
  paths,
  predictors,
  filename,
  name,
  chunk_size = 50L,
  overwrite = TRUE
)
```

## Arguments

- paths:

  Character vector of single-layer binary raster files.

- predictors:

  Predictor raster or path vector used to define the valid output
  domain.

- filename:

  Output raster path.

- name:

  Output layer name.

- chunk_size:

  Maximum rasters in an intermediate sum. Must be at least two. Default
  `50L`.

- overwrite:

  Whether `filename` may be replaced. Default `TRUE`.

## Value

A file-backed, single-layer
[`terra::SpatRaster`](https://rspatial.github.io/terra/reference/SpatRaster-class.html)
containing the summed binary rasters.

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
sum_binary_files_tree(paths, r, out, "richness", chunk_size = 2)
#> class       : SpatRaster
#> size        : 1, 2, 1  (nrow, ncol, nlyr)
#> resolution  : 180, 180  (x, y)
#> extent      : -180, 180, -90, 90  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (EPSG:4326)
#> source      : file1e7b40e80661.tif
#> varname     : SpeciesPoolR_richness_level_2_1e7b5ab66e60
#> name        : richness
#> min value   :        2
#> max value   :        2
unlink(c(paths, out))
```
