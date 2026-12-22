# Compute Species Richness

Sums a multi-layer binary presence/absence stack across species, cell by
cell.

## Usage

``` r
calc_richness(Binary, name = "Richness")
```

## Arguments

- Binary:

  A multi-layer binary (0/1) `SpatRaster`, one layer per species (as
  produced by
  [`threshold_suitability()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/threshold_suitability.md)),
  or a list of single-layer branches to be combined first (e.g. a
  branched `Binary_baseline` referenced as a whole).

- name:

  Name for the resulting layer. Default `"Richness"`.

## Value

A single-layer `SpatRaster` of species richness (count of species
meeting the presence criteria per cell). `NA` is preserved wherever
every input layer was `NA`.

## Examples

``` r
r <- terra::rast(nrows = 1, ncols = 2, nlyrs = 3, vals = c(1, 1, 1, 0, 0, 1))
names(r) <- c("A", "B", "C")
calc_richness(r)
#> class       : SpatRaster
#> size        : 1, 2, 1  (nrow, ncol, nlyr)
#> resolution  : 180, 180  (x, y)
#> extent      : -180, 180, -90, 90  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (CRS84) (OGC:CRS84)
#> source(s)   : memory
#> name        : Richness
#> min value   :        2
#> max value   :        2
```
