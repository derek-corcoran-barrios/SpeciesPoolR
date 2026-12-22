# Filter Valid Species Presences

Removes malformed, empty, duplicated, and spatially invalid occurrence
datasets.

## Usage

``` r
filter_valid_presences(x)
```

## Arguments

- x:

  A data frame or list of data frames returned by
  [`get_presences()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/get_presences.md).

## Value

A list of cleaned, non-empty presence data frames.

## Examples

``` r
obs <- data.frame(species = "A", genus = "A", family = "F",
                  decimalLongitude = c(10, 11, 10, 11),
                  decimalLatitude = c(55, 55, 56, 56))
filter_valid_presences(rbind(obs, obs))
#> [[1]]
#>   species genus family decimalLongitude decimalLatitude
#> 1       A     A      F               10              55
#> 2       A     A      F               11              55
#> 3       A     A      F               10              56
#> 4       A     A      F               11              56
#> 
```
