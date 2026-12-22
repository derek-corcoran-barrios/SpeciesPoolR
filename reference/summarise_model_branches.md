# Summarize per-species model branches

Converts dynamically branched model results into a compact model audit.
Each branch is expected to be a one-element named list, as returned by
[`FitSpeciesModels()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/FitSpeciesModels.md).
A `NULL` model is retained in the audit with `model_ok = FALSE`.

## Usage

``` r
summarise_model_branches(model_branches)
```

## Arguments

- model_branches:

  List of dynamically branched model results.

## Value

A data frame with `species`, `model_ok`, and `model_class`.

## Examples

``` r
summarise_model_branches(list(list(A = 1), list(B = NULL)))
#>   species model_ok model_class
#> 1       A     TRUE     numeric
#> 2       B    FALSE        <NA>
```
