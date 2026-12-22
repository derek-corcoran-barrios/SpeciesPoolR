# Calculate Range-Size Rarity Across Scenarios

Applies
[`calc_range_rarity()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_range_rarity.md)
to every scenario in a `SpatRasterCollection`, using ONE fixed set of
baseline range-size weights.

## Usage

``` r
calc_range_rarity_scenarios(Binary_scenarios, Weights, names)
```

## Arguments

- Binary_scenarios:

  A `SpatRasterCollection` containing one multi-species binary raster
  stack per scenario.

- Weights:

  Baseline range-size weights produced by
  [`calc_range_weights()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_range_weights.md).

- names:

  Character vector of scenario names in the same order as
  `Binary_scenarios`.

## Value

A multi-layer `SpatRaster`, one range-size rarity layer per scenario,
named `"RangeRarity_<scenario>"`.

## Details

Reusing baseline weights is intentional. Species retain the same rarity
value under every scenario, so a scenario is rewarded when it creates or
retains suitable habitat for species that were geographically restricted
under the baseline.

## Examples

``` r
r <- terra::rast(nrows = 1, ncols = 2, nlyrs = 3, vals = c(1, 1, 1, 0, 0, 1))
names(r) <- c("A", "B", "C")
scenarios <- terra::sprc(list(a = r, b = r))
calc_range_rarity_scenarios(scenarios, calc_range_weights(r), c("a", "b"))
#> class       : SpatRaster
#> size        : 1, 2, 2  (nrow, ncol, nlyr)
#> resolution  : 180, 180  (x, y)
#> extent      : -180, 180, -90, 90  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (CRS84) (OGC:CRS84)
#> source(s)   : memory
#> names       : RangeRarity_a, RangeRarity_b
#> min values  :           1.5,           1.5
#> max values  :           1.5,           1.5
```
