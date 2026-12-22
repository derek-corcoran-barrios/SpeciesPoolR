# Mask Every Scenario's Suitability Stack by Per-Species Buffers

Applies
[`mask_suitability_stack()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/mask_suitability_stack.md)
to every member of a scenario `SpatRasterCollection` (e.g.
[`PredictScenarios()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/PredictScenarios.md)'s
output), reusing the same `buffer` for each – buffers don't change per
scenario.

## Usage

``` r
mask_suitability_scenarios(Suitability_scenarios, buffer)
```

## Arguments

- Suitability_scenarios:

  A `SpatRasterCollection`, one multi-species suitability stack per
  scenario.

- buffer:

  A list of per-species dispersal-buffer `SpatVector`s.

## Value

A `SpatRasterCollection`, one masked stack per scenario.

## Examples

``` r
r <- terra::rast(nrows = 2, ncols = 2, vals = c(1, 0, 1, 1))
names(r) <- "A"
obs <- data.frame(species = "A", genus = "A", family = "F",
                  decimalLongitude = c(10, 11, 10, 11),
                  decimalLatitude = c(55, 55, 56, 56))
scenarios <- terra::sprc(list(a = r, b = r))
mask_suitability_scenarios(scenarios, list(make_buffer(obs)))
#> class       : SpatRasterCollection
#> length      : 2
#> nrow        : 2, 2
#> ncol        : 2, 2
#> nlyr        : 1, 1
#> extent      : -180, 180, -90, 90  (xmin, xmax, ymin, ymax)
#> crs (first) : lon/lat WGS 84 (CRS84) (OGC:CRS84)
#> names       : a, b
```
