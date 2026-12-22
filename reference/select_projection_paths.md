# Validate and select binary projection paths

Selects exactly one binary raster for every successfully fitted,
non-excluded species in one scenario. Missing summaries, duplicated
species, missing paths, and missing files are treated as unresolved
errors. The returned vector is ordered to match the model audit, making
downstream reductions deterministic.

## Usage

``` r
select_projection_paths(
  projection_summary,
  model_audit,
  scenario,
  exclusions = NULL,
  require_files = TRUE
)
```

## Arguments

- projection_summary:

  Projection summary table containing `scenario`, `species`, and
  `binary_path`.

- model_audit:

  Model audit from
  [`summarise_model_branches()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/summarise_model_branches.md).

- scenario:

  Scenario to select.

- exclusions:

  Optional data frame with `species`, or a character vector of species
  approved for terminal exclusion.

- require_files:

  If `TRUE` (default), verify that every selected path exists.

## Value

A named character vector of binary raster paths, with species names as
names.

## Details

`exclusions` may be supplied manually for recovery of an older cached
run, but new pipelines should derive it with
[`projection_exclusions()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/projection_exclusions.md)
from standardized status markers.

## Examples

``` r
models <- data.frame(species = "A", model_ok = TRUE)
summary <- data.frame(species = "A", scenario = "current", binary_path = "a.tif")
select_projection_paths(summary, models, "current", require_files = FALSE)
#> Using 1 species for `current`; excluding 0 terminal species.
#>       A 
#> "a.tif" 
```
