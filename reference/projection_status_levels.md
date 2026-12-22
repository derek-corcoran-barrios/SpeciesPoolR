# List recognized projection statuses

Returns the controlled vocabulary used by
[`projection_status_record()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/projection_status_record.md),
[`make_projection_audit()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/make_projection_audit.md),
and the projection-status marker files. A status describes a branch
outcome, not biological absence. In particular,
`"no_finite_suitability"` must never be replaced with a zero raster.

## Usage

``` r
projection_status_levels()
```

## Value

A character vector of recognized status values.

## Examples

``` r
projection_status_levels()
#> [1] "projected"                         "model_failed"                     
#> [3] "insufficient_complete_presences"   "no_finite_suitability"            
#> [5] "non_finite_threshold"              "skipped_current_projection_failed"
#> [7] "prediction_error"                  "model_branch_missing"             
#> [9] "projection_missing"               
```
