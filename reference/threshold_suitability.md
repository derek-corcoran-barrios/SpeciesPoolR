# Threshold a Suitability Raster into Binary Presence/Absence

Applies each species' own threshold (from
[`create_thresholds()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/create_thresholds.md))
to its suitability layer, converting continuous suitability into binary
(0/1) presence/absence. Works on a single-species layer or a
multi-species stack alike – matches thresholds to layers by name, so
`Model`'s layer names must be species names, matching
`Thresholds$species`.

## Usage

``` r
threshold_suitability(Model, Thresholds, threshold = "Thres_95")
```

## Arguments

- Model:

  A `SpatRaster` (one or more layers) of predicted suitability, one
  layer per species, layer-named by species.

- Thresholds:

  A data frame with columns `species` and a threshold column (see
  `threshold`), as produced by
  [`create_thresholds()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/create_thresholds.md).

- threshold:

  Which threshold column to use. Default `"Thres_95"`.

## Value

A `SpatRaster`, same shape as `Model`, with each layer recoded to 1
(suitability at or above that species' threshold) or 0 (below it). `NA`
is preserved wherever `Model` was `NA`.

## Examples

``` r
r <- terra::rast(nrows = 2, ncols = 2, vals = c(1, 0, 1, 1))
names(r) <- "A"
th <- data.frame(species = "A", Thres_95 = 0.5)
threshold_suitability(r, th)
#> class       : SpatRaster
#> size        : 2, 2, 1  (nrow, ncol, nlyr)
#> resolution  : 180, 90  (x, y)
#> extent      : -180, 180, -90, 90  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (CRS84) (OGC:CRS84)
#> source(s)   : memory
#> name        : A
#> min value   : 0
#> max value   : 1
```
