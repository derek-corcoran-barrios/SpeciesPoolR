# Read projection-status markers

Read projection-status markers

## Usage

``` r
read_projection_status(paths)
```

## Arguments

- paths:

  Character vector of marker CSV files written by
  [`write_projection_status()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/write_projection_status.md).

## Value

A data frame containing all marker rows plus `status_file`, the source
path for each row.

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
