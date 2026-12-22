# Generate a Phylogenetic Tree for a Species List

Builds a phylogenetic tree via
[`V.PhyloMaker::phylo.maker()`](https://rdrr.io/pkg/V.PhyloMaker/man/phylo.maker.html),
using the vascular-plant megaphylogeny. This legacy helper requires the
optional package available at
<https://github.com/jinyizju/V.PhyloMaker>. For the group-specific
workflow, see
[`build_rtrees_tree()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/build_rtrees_tree.md).

## Usage

``` r
generate_tree(DF)
```

## Arguments

- DF:

  A data frame with columns `species`, `genus`, and `family`.

## Value

A phylogenetic tree object from
[`V.PhyloMaker::phylo.maker()`](https://rdrr.io/pkg/V.PhyloMaker/man/phylo.maker.html).

## Examples

``` r
if (interactive()) {
  generate_tree(data.frame(species = c("Quercus robur", "Fagus sylvatica"),
                           genus = c("Quercus", "Fagus"), family = "Fagaceae"))
}
```
