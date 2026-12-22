# Create one standardized projection-status record

Creates the one-row table written by a per-species, per-scenario
projection branch. Successful and unsuccessful branches use exactly the
same schema, which lets downstream audits distinguish a terminal
scientific exclusion from an unresolved computing failure.

## Usage

``` r
projection_status_record(
  species,
  scenario,
  status,
  reason = NA_character_,
  binary_path = NA_character_,
  threshold_path = NA_character_,
  summary_path = NA_character_,
  finite_cells = NA_real_,
  complete_presence_records = NA_integer_
)
```

## Arguments

- species:

  Scientific name represented by the branch.

- scenario:

  Scenario name, including `"current"` for the baseline.

- status:

  One value returned by
  [`projection_status_levels()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/projection_status_levels.md).

- reason:

  Human-readable explanation. Use `NA_character_` when no explanation is
  needed.

- binary_path, threshold_path, summary_path:

  Paths to branch products, or `NA_character_` when that product was not
  created.

- finite_cells:

  Number of usable cells in the continuous suitability raster, or
  `NA_real_` if it was not evaluated.

- complete_presence_records:

  Number of occurrence records with complete predictor values, or
  `NA_integer_` if it was not evaluated.

## Value

A one-row data frame following the SpeciesPoolR projection-status
schema.

## Examples

``` r
record <- projection_status_record("A", "current", "model_failed")
record
#>   species scenario       status reason binary_path threshold_path summary_path
#> 1       A  current model_failed   <NA>        <NA>           <NA>         <NA>
#>   finite_cells complete_presence_records
#> 1           NA                        NA
```
