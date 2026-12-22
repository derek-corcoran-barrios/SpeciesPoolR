# Write a projection-status marker

Writes one status record to a human-readable CSV file suitable for a
`targets` target with `format = "file"`. Failed branches should return
this marker path instead of returning a zero suitability raster.

## Usage

``` r
write_projection_status(status_record, filename, overwrite = TRUE)
```

## Arguments

- status_record:

  A one-row table from
  [`projection_status_record()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/projection_status_record.md)
  or
  [`assess_projection_status()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/assess_projection_status.md).

- filename:

  Output CSV path.

- overwrite:

  Whether an existing marker may be replaced. Default `TRUE`, which
  makes rerun targets idempotent.

## Value

`filename`, invisibly.

## Examples

``` r
record <- projection_status_record("A", "current", "model_failed")
f <- tempfile(fileext = ".csv")
write_projection_status(record, f)
read_projection_status(f)
#> # A tibble: 1 × 10
#>   species scenario status       reason binary_path threshold_path summary_path
#>   <chr>   <chr>    <chr>        <chr>  <chr>       <chr>          <chr>       
#> 1 A       current  model_failed NA     NA          NA             NA          
#> # ℹ 3 more variables: finite_cells <dbl>, complete_presence_records <int>,
#> #   status_file <chr>
unlink(f)
```
