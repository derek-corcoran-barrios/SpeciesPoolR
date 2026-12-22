# List terminal projection exclusions

Terminal statuses describe species which cannot be included in
comparable richness or diversity products without changing the data or
model. By contrast, `"prediction_error"`, `"model_branch_missing"`, and
`"projection_missing"` are unresolved failures which should be retried
or investigated rather than silently excluded.

## Usage

``` r
projection_terminal_statuses()
```

## Value

A character vector containing the default terminal statuses.

## Examples

``` r
projection_terminal_statuses()
#> [1] "model_failed"                      "insufficient_complete_presences"  
#> [3] "no_finite_suitability"             "non_finite_threshold"             
#> [5] "skipped_current_projection_failed"
```
