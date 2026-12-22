# Calculate Rarity Weights for Species

Calculates rarity weights from species occurrence counts using
[`Rarity::rWeights()`](https://rdrr.io/pkg/Rarity/man/rWeights.html).
Purely tabular (no geometry involved), unchanged from the
pre-`geotargets` version of this package.

## Usage

``` r
calc_rarity_weight(df)
```

## Arguments

- df:

  A data frame with columns `species` and `N` (occurrence counts), e.g.
  [`count_presences()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/count_presences.md)'s
  output.

## Value

A data.frame (from
[`Rarity::rWeights()`](https://rdrr.io/pkg/Rarity/man/rWeights.html):
columns `Q`, `R`, `W`, `cut.off`), with species as row names – not a
named vector.

## Examples

``` r
counts <- data.frame(species = c("A", "B", "C"), N = c(2, 5, 10))
calc_rarity_weight(counts)
#> Rarity cut-off point: 0.35 / 3.5 
#>    Q R W cut.off
#> A  2 1 1    0.35
#> B  5 0 0    0.35
#> C 10 0 0    0.35
```
