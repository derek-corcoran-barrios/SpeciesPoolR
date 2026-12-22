# Calculate Phylogenetic Diversity Across a Collection of Scenarios

Applies
[`calc_pd_raster()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_pd_raster.md)
to every member of a scenario `SpatRasterCollection`, reusing the same
tree for each – the phylogeny doesn't depend on land use.

## Usage

``` r
calc_pd_scenarios(Binary_scenarios, Tree, names)
```

## Arguments

- Binary_scenarios:

  A `SpatRasterCollection`, one binary multi-species stack per scenario.

- Tree:

  A phylogenetic tree, as produced by
  [`generate_tree()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/generate_tree.md).

- names:

  Character vector of scenario names, in the same order as
  `Binary_scenarios`.

## Value

A multi-layer `SpatRaster`, one PD layer per scenario, named
`"PD_<scenario>"`.

## Examples

``` r
r <- terra::rast(nrows = 1, ncols = 2, nlyrs = 3, vals = c(1, 1, 1, 0, 0, 1))
names(r) <- c("A", "B", "C")
tree <- ape::read.tree(text = "((A:1,B:1):1,C:2);")
scenarios <- terra::sprc(list(a = r, b = r))
calc_pd_scenarios(scenarios, list(scenario.3 = tree), c("a", "b"))
#> class       : SpatRaster
#> size        : 1, 2, 2  (nrow, ncol, nlyr)
#> resolution  : 180, 180  (x, y)
#> extent      : -180, 180, -90, 90  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (CRS84) (OGC:CRS84)
#> source(s)   : memory
#> names       : PD_a, PD_b
#> min values  :    2,    2
#> max values  :    4,    4
```
