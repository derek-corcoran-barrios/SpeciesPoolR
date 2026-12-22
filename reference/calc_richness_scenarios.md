# Compute Richness Across a Collection of Scenarios

Applies
[`calc_richness()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_richness.md)
to every member of a scenario `SpatRasterCollection`.

## Usage

``` r
calc_richness_scenarios(Binary_scenarios, names)
```

## Arguments

- Binary_scenarios:

  A `SpatRasterCollection`, one binary multi-species stack per scenario.

- names:

  Character vector of scenario names, in the same order as
  `Binary_scenarios` (e.g. `Scenario_specs$scenario`).

## Value

A multi-layer `SpatRaster`, one richness layer per scenario, named
`"Richness_<scenario>"`.

## Examples

``` r
r <- terra::rast(nrows = 1, ncols = 2, nlyrs = 3, vals = c(1, 1, 1, 0, 0, 1))
names(r) <- c("A", "B", "C")
scenarios <- terra::sprc(list(a = r, b = r))
calc_richness_scenarios(scenarios, c("a", "b"))
#> class       : SpatRaster
#> size        : 1, 2, 2  (nrow, ncol, nlyr)
#> resolution  : 180, 180  (x, y)
#> extent      : -180, 180, -90, 90  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (CRS84) (OGC:CRS84)
#> source(s)   : memory
#> names       : Richness_a, Richness_b
#> min values  :          2,          2
#> max values  :          2,          2
```
