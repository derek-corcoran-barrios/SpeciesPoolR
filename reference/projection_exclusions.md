# Derive terminal species exclusions from a projection audit

Converts reason-coded terminal branch outcomes into a species-level
table suitable for the `exclusions` argument of
[`select_projection_paths()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/select_projection_paths.md).
This is the automatic replacement for maintaining a hard-coded
blacklist. Unresolved statuses such as `"prediction_error"` and
`"projection_missing"` are deliberately not converted to exclusions.

## Usage

``` r
projection_exclusions(
  projection_audit,
  terminal_statuses = projection_terminal_statuses()
)
```

## Arguments

- projection_audit:

  Data frame from
  [`make_projection_audit()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/make_projection_audit.md).

- terminal_statuses:

  Statuses which justify exclusion from all comparable scenarios.
  Defaults to
  [`projection_terminal_statuses()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/projection_terminal_statuses.md).

## Value

A species-level data frame with `species`, `status`, `trigger_status`,
`scenario`, and `reason`.

## Examples

``` r
record <- projection_status_record("A", "current", "model_failed")
projection_exclusions(record)
#>   species                    status trigger_status scenario
#> 1       A excluded_from_comparisons   model_failed  current
#>                                      reason
#> 1 Terminal projection status: model_failed.
```
