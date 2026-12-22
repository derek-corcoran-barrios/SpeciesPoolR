# Audit species coverage in a phylogenetic tree

Matches requested species to tree tips after normalizing spaces, dots,
and underscores. Terminal stars added by `rtrees` to mark grafts are
ignored during matching. When available, the original `rtrees`
graft-status text is included without using it as a substitute for an
actual tip match.

## Usage

``` r
audit_tree_coverage(species, Tree, group = NULL)
```

## Arguments

- species:

  Character vector or data frame containing the requested species.

- Tree:

  One `phylo`, an rtrees result, or a legacy V.PhyloMaker result
  containing `scenario.3`.

- group:

  Optional rtrees group. If omitted, the attribute written by
  [`build_rtrees_tree()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/build_rtrees_tree.md)
  is used.

## Value

A data frame with one row per requested species and columns `group`,
`species`, `normalized_species`, `tree_tip`, `matched`,
`coverage_status`, and `graft_status`.

## Examples

``` r
tree <- ape::read.tree(text = "((A:1,B:1):1,C:2);")
audit_tree_coverage(c("A", "C", "D"), tree)
#>   group species normalized_species tree_tip matched   coverage_status
#> 1  <NA>       A                  A        A    TRUE           matched
#> 2  <NA>       C                  C        C    TRUE           matched
#> 3  <NA>       D                  D     <NA>   FALSE missing_from_tree
#>   graft_status
#> 1         <NA>
#> 2         <NA>
#> 3         <NA>
```
