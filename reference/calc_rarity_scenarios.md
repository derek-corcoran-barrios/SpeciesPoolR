# Calculate Rarity Across a Collection of Scenarios

Applies
[`calc_rarity_raster()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_rarity_raster.md)
to every member of a scenario `SpatRasterCollection`, reusing the same
rarity weights for each – weights are calibrated from real occurrence
counts, not from any one scenario.

## Usage

``` r
calc_rarity_scenarios(Binary_scenarios, RW, names)
```

## Arguments

- Binary_scenarios:

  A `SpatRasterCollection`, one binary multi-species stack per scenario.

- RW:

  Rarity weights, as produced by
  [`calc_rarity_weight()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_rarity_weight.md).

- names:

  Character vector of scenario names, in the same order as
  `Binary_scenarios`.

## Value

A multi-layer `SpatRaster`, one rarity layer per scenario, named
`"Rarity_<scenario>"`.

## Examples

``` r
r <- terra::rast(nrows = 1, ncols = 2, nlyrs = 3, vals = c(1, 1, 1, 0, 0, 1))
names(r) <- c("A", "B", "C")
scenarios <- terra::sprc(list(a = r, b = r))
counts <- data.frame(species = c("A", "B", "C"), N = c(2, 5, 10))
calc_rarity_scenarios(scenarios, calc_rarity_weight(counts), c("a", "b"))
#> Rarity cut-off point: 0.35 / 3.5 
#> class       : SpatRaster
#> size        : 1, 2, 2  (nrow, ncol, nlyr)
#> resolution  : 180, 180  (x, y)
#> extent      : -180, 180, -90, 90  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (CRS84) (OGC:CRS84)
#> source(s)   : memory
#> names       : Rarity_a, Rarity_b
#> min values  :      0.5,      0.5
#> max values  :      0.5,      0.5
```
