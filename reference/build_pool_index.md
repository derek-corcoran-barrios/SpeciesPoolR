# Index and evaluate species pools across scenarios

Build a reusable SQLite database from aligned binary raster files. Query
the predicted presences for one allocation, or summarise it without
transferring the full assemblage table to R. Use a common species set
across scenarios (see
[`select_projection_paths()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/select_projection_paths.md)).

## Usage

``` r
build_pool_index(paths, db, block_rows = 256L)

query_pool(db, selection)

summarise_pool(db, selection, cell_area_km2, thresholds_km2 = c(10, 500))
```

## Arguments

- paths:

  Named list of scenarios, each a named character vector of single-layer
  raster paths. Vector names are species. Values must be zero or one.
  Any missing prediction invalidates that scenario and cell.

- db:

  Path to a SQLite file. Building requires a new file.

- block_rows:

  Maximum raster rows read at once.

- selection:

  Data frame with integer-valued `cell` (one-based terra cell numbers)
  and `scenario` (scenario names), one row per selected cell.

- cell_area_km2:

  Positive area of one cell in square kilometres. Use only for
  equal-area cells. No units are inferred from coordinates.

- thresholds_km2:

  Finite non-negative areas. Comparisons are strict.

## Value

`build_pool_index()` returns the database path invisibly. `query_pool()`
returns a data frame of cell, scenario and species for presences only.
`summarise_pool()` returns a list with `cells` (including zero
richness), `species` (including zero area), `thresholds` (fraction of
all indexed species exceeding each area), and `turnover` (median
pairwise dissimilarities across unique orthogonal neighbours, excluding
pairs of two empty cells). With no informative pairs, medians are NA.

## Examples

``` r
r <- terra::rast(nrows = 1, ncols = 3, vals = c(1, 1, 0))
f <- tempfile(fileext = ".tif")
terra::writeRaster(r, f)
db <- tempfile(fileext = ".sqlite")
build_pool_index(list(meadow = c(clover = f)), db)
plan <- data.frame(cell = 1:3, scenario = "meadow")
query_pool(db, plan)
#>   cell scenario species
#> 1    1   meadow  clover
#> 2    2   meadow  clover
summarise_pool(db, plan, cell_area_km2 = 0.04, thresholds_km2 = 0.05)
#> $cells
#>   cell scenario richness
#> 1    1   meadow        1
#> 2    2   meadow        1
#> 3    3   meadow        0
#> 
#> $species
#>   species cells area_km2
#> 1  clover     2     0.08
#> 
#> $thresholds
#>   threshold_km2 proportion
#> 1          0.05          1
#> 
#> $turnover
#>   pairs empty_pairs sorensen jaccard
#> 1     2           0      0.5     0.5
#> 
unlink(c(db, f))
```
