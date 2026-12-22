# Threshold Every Scenario's Masked Suitability into Binary Presence

Applies
[`threshold_suitability()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/threshold_suitability.md)
to every member of a scenario `SpatRasterCollection`, reusing the same
`Thresholds` for each – thresholds are calibrated from real occurrence
data, not from any one scenario.

## Usage

``` r
threshold_suitability_scenarios(
  Masked_scenarios,
  Thresholds,
  threshold = "Thres_95"
)
```

## Arguments

- Masked_scenarios:

  A `SpatRasterCollection`, one masked multi-species suitability stack
  per scenario, as produced by
  [`mask_suitability_scenarios()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/mask_suitability_scenarios.md).

- Thresholds, threshold:

  See
  [`threshold_suitability()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/threshold_suitability.md).

## Value

A `SpatRasterCollection`, one binary multi-species stack per scenario.

## Examples

``` r
r <- terra::rast(nrows = 2, ncols = 2, vals = c(1, 0, 1, 1))
names(r) <- "A"
th <- data.frame(species = "A", Thres_95 = 0.5)
scenarios <- terra::sprc(list(a = r, b = r))
threshold_suitability_scenarios(scenarios, th)
#> class       : SpatRasterCollection
#> length      : 2
#> nrow        : 2, 2
#> ncol        : 2, 2
#> nlyr        : 1, 1
#> extent      : -180, 180, -90, 90  (xmin, xmax, ymin, ymax)
#> crs (first) : lon/lat WGS 84 (CRS84) (OGC:CRS84)
#> names       : a, b
```
