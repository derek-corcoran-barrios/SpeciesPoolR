# Calculate file-backed phylogenetic diversity

Calculates Faith's phylogenetic diversity from named, single-layer
binary raster files. Raster values are read in spatial blocks and
converted to a sparse presence matrix. Tree edges are represented once
as a sparse species-by-edge matrix, so the complete study-area
cells-by-species matrix is never materialized.

## Usage

``` r
calc_pd_files(
  paths,
  Tree,
  template,
  filename,
  name = "PD",
  include_root = FALSE,
  unmatched = c("error", "drop"),
  align = c("error", "near"),
  max_cells_per_block = 20000L,
  overwrite = TRUE,
  verbose = TRUE
)
```

## Arguments

- paths:

  Named character vector of single-layer binary raster files. Names must
  be species names, for example the output of
  [`select_projection_paths()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/select_projection_paths.md).

- Tree:

  One rooted `phylo` with finite branch lengths. Legacy V.PhyloMaker
  results containing `scenario.3` are also accepted.

- template:

  A
  [`terra::SpatRaster`](https://rspatial.github.io/terra/reference/SpatRaster-class.html)
  or raster file path vector defining the output geometry and common
  non-missing domain.

- filename:

  Output GeoTIFF path.

- name:

  Output raster-layer name. Default `"PD"`.

- include_root:

  Whether to include branches from the assemblage's most recent common
  ancestor to the tree root. Default `FALSE`.

- unmatched:

  How species files absent from the tree are handled. `"error"` is the
  safe default; `"drop"` explicitly excludes them.

- align:

  Geometry handling. `"error"` requires every binary raster to match
  `template`; `"near"` uses nearest-neighbour alignment.

- max_cells_per_block:

  Maximum number of spatial cells read per block. Memory also scales
  with the number of species in this tree group.

- overwrite:

  Whether `filename` may be replaced. Default `TRUE`.

- verbose:

  Whether to report block progress. Default `TRUE`.

## Value

A file-backed, single-layer
[`terra::SpatRaster`](https://rspatial.github.io/terra/reference/SpatRaster-class.html)
in the branch-length units of `Tree`.

## Details

Missing values in a species raster are treated as absence inside the
common template domain, matching the existing richness reduction. Cells
outside that domain remain `NA` in the output.

With the default `include_root = FALSE`, an edge contributes to a cell
only when at least one, but not all, species present in that cell
descend from the edge. This is the minimal subtree connecting the
present species and is equivalent to
`picante::pd(..., include.root = FALSE)` for assemblages with at least
two species. Consistent with
[`calc_pd_raster()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_pd_raster.md),
empty and single-species cells are recorded as PD zero rather than `NA`.

## Examples

``` r
r <- terra::rast(nrows = 1, ncols = 2, nlyrs = 3, vals = c(1, 1, 1, 0, 0, 1))
names(r) <- c("A", "B", "C")
paths <- stats::setNames(rep(NA_character_, 3), names(r))
for (i in 1:3) {
  paths[i] <- tempfile(fileext = ".tif")
  terra::writeRaster(terra::subset(r, i), paths[i])
}
out <- tempfile(fileext = ".tif")
tree <- ape::read.tree(text = "((A:1,B:1):1,C:2);")
calc_pd_files(paths, tree, r, out, verbose = FALSE)
#> class       : SpatRaster
#> size        : 1, 2, 1  (nrow, ncol, nlyr)
#> resolution  : 180, 180  (x, y)
#> extent      : -180, 180, -90, 90  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (EPSG:4326)
#> source      : file1e943b1412ad.tif
#> name        : PD
#> min value   :  2
#> max value   :  4
unlink(c(paths, out))
```
