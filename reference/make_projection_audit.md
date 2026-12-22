# Build a complete projection audit

Expands all expected species-by-scenario combinations and joins model
outcomes, projection summaries, and optional standardized status
markers. Status markers take precedence over inferred outcomes. Without
markers, a summary row is treated as `"projected"`; a missing row from a
successful model is treated as the unresolved status
`"projection_missing"`.

## Usage

``` r
make_projection_audit(
  valid_presences,
  model_audit,
  current_summary = NULL,
  scenario_summary = NULL,
  scenarios = character(),
  projection_statuses = NULL
)
```

## Arguments

- valid_presences:

  A named list of valid occurrence data frames, one occurrence data
  frame containing `species`, or a character vector of expected species
  names.

- model_audit:

  Data frame from
  [`summarise_model_branches()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/summarise_model_branches.md).

- current_summary:

  Current-projection summary data frame.

- scenario_summary:

  Scenario-projection summary data frame.

- scenarios:

  Character vector of scenario names, excluding `"current"`.

- projection_statuses:

  Optional status data frame or vector of marker paths read by
  [`read_projection_status()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/read_projection_status.md).
  New pipelines should supply these markers; the summary-only behavior
  supports older cached runs.

## Value

One row per expected species and scenario, including `model_ok`,
`projected`, `status`, `reason`, `binary_path`, and marker diagnostics.

## Examples

``` r
models <- data.frame(species = "A", model_ok = TRUE)
summary <- data.frame(species = "A", scenario = "current", binary_path = "a.tif")
make_projection_audit("A", models, current_summary = summary)
#>   scenario species model_ok model_class binary_path threshold_path summary_path
#> 1  current       A     TRUE        <NA>       a.tif           <NA>         <NA>
#>   finite_cells complete_presence_records status_file projected    status reason
#> 1           NA                        NA        <NA>      TRUE projected   <NA>
```
