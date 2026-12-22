# Calculate the Index of Relative Rarity, Cell by Cell

Computes [`Rarity::Irr()`](https://rdrr.io/pkg/Rarity/man/Irr.html) once
for every non-`NA` cell in a binary presence/absence stack, rather than
the pre-`geotargets` version's per-land-use-category loop over a
long-format table – same underlying calculation, done directly on the
raster.

## Usage

``` r
calc_rarity_raster(Binary, RW)
```

## Arguments

- Binary:

  A multi-layer binary (0/1) `SpatRaster`, one layer per species,
  layer-named by species.

- RW:

  Rarity weights, as produced by
  [`calc_rarity_weight()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_rarity_weight.md)
  – a data.frame with species as row names (not
  [`names()`](https://rspatial.github.io/terra/reference/names.html)),
  per how
  [`Rarity::rWeights()`](https://rdrr.io/pkg/Rarity/man/rWeights.html)/[`Rarity::Irr()`](https://rdrr.io/pkg/Rarity/man/Irr.html)
  expect it.

## Value

A single-layer `SpatRaster` of Irr values, `NA` wherever `Binary` was
`NA`.

## Examples

``` r
r <- terra::rast(nrows = 1, ncols = 2, nlyrs = 3, vals = c(1, 1, 1, 0, 0, 1))
names(r) <- c("A", "B", "C")
counts <- data.frame(species = c("A", "B", "C"), N = c(2, 5, 10))
calc_rarity_raster(r, calc_rarity_weight(counts))
#> Rarity cut-off point: 0.35 / 3.5 
#> class       : SpatRaster
#> size        : 1, 2, 1  (nrow, ncol, nlyr)
#> resolution  : 180, 180  (x, y)
#> extent      : -180, 180, -90, 90  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (CRS84) (OGC:CRS84)
#> source(s)   : memory
#> name        : Rarity
#> min value   :    0.5
#> max value   :    0.5
```
