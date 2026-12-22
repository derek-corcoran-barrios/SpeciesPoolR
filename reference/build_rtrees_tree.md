# Build one rtrees phylogeny

Builds a single group-specific phylogeny with
[`rtrees::get_tree()`](https://daijiang.github.io/rtrees/reference/get_tree.html).
When a taxon uses a posterior collection, `tree_index` selects one
megatree before species are grafted. This avoids accidentally
constructing all posterior trees during a pilot run and makes the
selected tree reproducible.

## Usage

``` r
build_rtrees_tree(
  species,
  group,
  tree = NULL,
  tree_index = 1L,
  scenario = c("at_basal_node", "random_below_basal"),
  show_grafted = FALSE,
  tree_by_user = NULL,
  progress = "none",
  ...,
  .tree_builder = NULL
)
```

## Arguments

- species:

  A character vector of species names, or a data frame with
  case-insensitive `species`, `genus`, and `family` columns. Optional
  `close_sp` and `close_genus` columns are retained.

- group:

  One group returned by
  [`classify_rtrees_group()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/classify_rtrees_group.md).

- tree:

  Optional user-supplied `phylo` or `multiPhylo`. When omitted, the
  default megatree for `group` is loaded from `megatrees`.

- tree_index:

  One-based tree to select from a posterior `multiPhylo`. Default `1L`.

- scenario:

  Grafting scenario passed to
  [`rtrees::get_tree()`](https://daijiang.github.io/rtrees/reference/get_tree.html).

- show_grafted:

  Whether `rtrees` should append stars to grafted tip labels. Default
  `FALSE`; graft status remains available in the returned tree's
  `graft_status` table.

- tree_by_user:

  Whether `tree` is user supplied. `NULL` detects this from whether
  `tree` was supplied.

- progress:

  Progress-bar style passed as `.progress` to `rtrees`.

- ...:

  Additional named arguments passed to
  [`rtrees::get_tree()`](https://daijiang.github.io/rtrees/reference/get_tree.html).

- .tree_builder:

  Optional replacement for
  [`rtrees::get_tree()`](https://daijiang.github.io/rtrees/reference/get_tree.html),
  used for controlled testing.

## Value

One `phylo` object, with requested species, group, and tree index
recorded as attributes.

## Details

A taxonomic data frame with `species`, `genus`, and `family` is
recommended, especially for bees, butterflies, and species absent from a
megatree. Species names are converted to the underscore format required
by `rtrees`.

## Examples

``` r
if (interactive() && requireNamespace("rtrees", quietly = TRUE)) {
  build_rtrees_tree(c("Quercus robur", "Fagus sylvatica"), "plant")
}
```
