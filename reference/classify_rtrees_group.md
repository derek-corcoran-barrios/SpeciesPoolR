# Classify taxa into rtrees megatree groups

Assigns each row of a taxonomic table to the exact `taxon` label
expected by
[`rtrees::get_tree()`](https://daijiang.github.io/rtrees/reference/get_tree.html).
Unsupported rows receive `NA` instead of being silently assigned to an
unrelated tree.

## Usage

``` r
classify_rtrees_group(x)
```

## Arguments

- x:

  A data frame containing kingdom, class, and family columns.

## Value

A character vector with one value per row. Possible non-missing values
are `"plant"`, `"bird"`, `"mammal"`, `"amphibian"`, `"reptile"`,
`"shark_ray"`, `"fish"`, `"bee"`, and `"butterfly"`.

## Details

Plants are recognized from kingdom; vertebrate groups are recognized
from class; bees and butterflies are recognized from family. Column
names are matched case-insensitively, so both `kingdom` and `Kingdom`
are accepted.

## Examples

``` r
classify_rtrees_group(data.frame(kingdom = c("Plantae", "Animalia"),
                                 class = c("Magnoliopsida", "Aves"),
                                family = c("Fagaceae", "Corvidae")))
#> [1] "plant" "bird" 
```
