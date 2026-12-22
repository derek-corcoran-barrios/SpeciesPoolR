# Calculate Phylogenetic Diversity, Cell by Cell

Computes [`picante::pd()`](https://rdrr.io/pkg/picante/man/pd.html) once
for every non-`NA` cell in a binary presence/absence stack, rather than
the pre-`geotargets` version's per-land-use-category loop over a
long-format table.

## Usage

``` r
calc_pd_raster(Binary, Tree)
```

## Arguments

- Binary:

  A multi-layer binary (0/1) `SpatRaster`, one layer per species,
  layer-named by species.

- Tree:

  A phylogenetic tree, as produced by
  [`generate_tree()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/generate_tree.md).
  Uses the `scenario.3` tree, matching the pre-`geotargets` version.

## Value

A single-layer `SpatRaster` of PD values, `NA` wherever `Binary` was
`NA`. Cells with no species matching the tree get PD 0.

## Examples

``` r
r <- terra::rast(nrows = 1, ncols = 2, nlyrs = 3, vals = c(1, 1, 1, 0, 0, 1))
names(r) <- c("A", "B", "C")
tree <- ape::read.tree(text = "((A:1,B:1):1,C:2);")
calc_pd_raster(r, list(scenario.3 = tree))
#> class       : SpatRaster
#> size        : 1, 2, 1  (nrow, ncol, nlyr)
#> resolution  : 180, 180  (x, y)
#> extent      : -180, 180, -90, 90  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (CRS84) (OGC:CRS84)
#> source(s)   : memory
#> name        : PD
#> min value   :  2
#> max value   :  4
```
