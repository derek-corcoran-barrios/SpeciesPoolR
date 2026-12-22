# Prioritise habitat restoration with SQLite species pools

Suppose you can restore 12 of 36 equal-cost sites. Should you choose the
richest sites first, or spread restoration across habitats so that more
species meet an area target? This offline example compares both
approaches against 99 random plans. It uses invented predictions and
species labels.

Each site covers 1 km². Each can become either meadow or wetland. The
budget covers only selected sites, so all reported areas refer to the
**restoration footprint**. Estimating net gains would also require a
baseline for those same sites.

``` r

library(SpeciesPoolR)
library(terra)
budget <- 12L
cell_area <- 1
target <- 2
```

## Build the index once

The example uses an equal-area grid with 1,000 m sides. Cell 1 is at the
top left. Numbers increase from left to right, then continue on the next
row. Several meadow species overlap in the west. Wetland specialists
occupy different parts of the east.

``` r

grid <- rast(nrows = 6, ncols = 6, xmin = 4000000, xmax = 4006000,
             ymin = 3000000, ymax = 3006000, crs = "EPSG:3035")
ids <- seq_len(ncell(grid))
x <- colFromCell(grid, ids)
y <- rowFromCell(grid, ids)

everywhere <- rep(TRUE, length(ids))
nowhere <- rep(FALSE, length(ids))
meadow <- list(
  generalist = everywhere, grass = x <= 4, clover = x <= 3,
  orchid = x <= 2, sedge = nowhere, reed = nowhere, rush = nowhere
)
wetland <- list(
  generalist = everywhere, grass = nowhere, clover = nowhere,
  orchid = nowhere, sedge = x >= 4, reed = x >= 4 & y <= 3,
  rush = x >= 4 & y >= 4
)

write_layers <- function(layers) {
  vapply(layers, function(present) {
    path <- tempfile(fileext = ".tif")
    writeRaster(setValues(grid, as.integer(present)), path)
    path
  }, character(1))
}
paths <- list(meadow = write_layers(meadow), wetland = write_layers(wetland))
db <- tempfile(fileext = ".sqlite")
build_pool_index(paths, db)
```

Each file contains a binary prediction for one species under one
scenario. A zero means a valid prediction of absence. A missing value
means the prediction is unknown. Selecting a cell with an unknown
prediction stops the query. Never substitute an all-zero layer for a
failed model.

SQLite stores the presences on disk. Reuse the database when the plan
changes. Rebuild it at a new path if the input projections change.

## Compare two ways to spend the same budget

A plan has one row per selected cell and one scenario per row. Query
each scenario separately to see the candidate assemblages. This small
example can hold them all in memory. For a large study with existing
candidate plans, skip directly to the summary step.

``` r

options_table <- expand.grid(cell = ids, scenario = names(paths),
                             stringsAsFactors = FALSE)
taxa <- names(paths$meadow)
presence <- do.call(rbind, lapply(names(paths), function(habitat) {
  query_pool(db, data.frame(cell = ids, scenario = habitat))
}))
head(presence)
```

    ##   cell scenario    species
    ## 1    1   meadow generalist
    ## 2    1   meadow      grass
    ## 3    1   meadow     clover
    ## 4    1   meadow     orchid
    ## 5    2   meadow generalist
    ## 6    2   meadow      grass

``` r

# Match each candidate to the species predicted there, including empty sites.
key <- function(d) paste(d$scenario, d$cell, sep = "/")
occurs <- matrix(FALSE, nrow(options_table), length(taxa),
                 dimnames = list(NULL, taxa))
occurs[cbind(match(key(presence), key(options_table)),
             match(presence$species, taxa))] <- TRUE
```

**Richness first** ranks candidates by the number of predicted species.
**Representation first** counts only species that still need more cells
to exceed the target. Once a species reaches 3 km², it contributes no
further points. The cutoff is strict, so exactly 2 km² is insufficient.

Both rules resolve ties by total richness and then candidate order.
After a choice, both habitat options for that cell leave the candidate
set. These are greedy rules. Neither guarantees a globally optimal plan.

``` r

choose_plan <- function(representation = FALSE) {
  available <- seq_len(nrow(options_table))
  selected <- integer()
  area <- numeric(length(taxa))
  richness <- rowSums(occurs)
  for (step in seq_len(budget)) {
    score <- richness
    if (representation) {
      score <- rowSums(occurs[, area <= target, drop = FALSE])
    }
    rank_order <- order(-score[available], -richness[available], available)
    pick <- available[rank_order[1]]
    selected <- c(selected, pick)
    area <- area + occurs[pick, ] * cell_area
    cell <- options_table$cell[pick]
    available <- available[options_table$cell[available] != cell]
  }
  options_table[selected, ]
}
plans <- list(Richness = choose_plan(), Representation = choose_plan(TRUE))
plans$Representation
```

    ##    cell scenario
    ## 1     1   meadow
    ## 2     2   meadow
    ## 7     7   meadow
    ## 40    4  wetland
    ## 41    5  wetland
    ## 42    6  wetland
    ## 58   22  wetland
    ## 59   23  wetland
    ## 60   24  wetland
    ## 8     8   meadow
    ## 13   13   meadow
    ## 14   14   meadow

``` r

draw_plans <- function(plans) {
  old <- par(mfrow = c(1, 2), mar = c(0.4, 0.4, 2.2, 0.4))
  on.exit(par(old))
  for (label in names(plans)) {
    plan <- plans[[label]]
    code <- integer(length(ids))
    code[plan$cell] <- match(plan$scenario, names(paths))
    plot(c(xmin(grid), xmax(grid)), c(ymin(grid), ymax(grid)), type = "n",
         axes = FALSE, xlab = "", ylab = "", asp = 1, main = label)
    centres <- xyFromCell(grid, ids)
    east <- centres[, 1]
    north <- centres[, 2]
    rect(east - 500, north - 500, east + 500, north + 500,
         col = c("#EAE8E2", "#276749", "#225BA0")[code + 1], border = "white")
    text(east, north, ids, col = ifelse(code == 0, "#525252", "white"))
  }
}
draw_plans(plans)
```

![Green squares are meadow, blue squares are wetland and grey squares
are outside the restoration footprint. Numbers identify the original
raster cells.](prioritisation_files/figure-html/maps-1.png)

Green squares are meadow, blue squares are wetland and grey squares are
outside the restoration footprint. Numbers identify the original raster
cells.

## Measure representation and turnover

[`summarise_pool()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/build_pool_index.md)
uses the indexed presences without returning the full species-by-cell
table. The denominator includes every successfully projected species in
the common index, including those with zero selected area. The result
reports fractions, so multiply by 100 for percentages.

``` r

evaluate <- function(plan) {
  stopifnot(nrow(plan) == budget, !anyDuplicated(plan$cell))
  summarise_pool(db, plan, cell_area_km2 = cell_area,
                 thresholds_km2 = c(target, 5))
}
results <- lapply(plans, evaluate)
metrics <- function(result) {
  data.frame(
    mean_richness = mean(result$cells$richness),
    above_2_pct = 100 * result$thresholds$proportion[1],
    above_5_pct = 100 * result$thresholds$proportion[2],
    result$turnover
  )
}
scores <- do.call(rbind, lapply(results, metrics))
round(scores, 2)
```

    ##                mean_richness above_2_pct above_5_pct pairs empty_pairs sorensen
    ## Richness                 4.0       57.14       57.14    16           0        0
    ## Representation           3.5      100.00       71.43    11           0        0
    ##                jaccard
    ## Richness             0
    ## Representation       0

The mean describes a selected cell. The percentages describe the entire
species pool. To see why those measures can disagree, compare areas for
each species by name.

``` r

area_table <- data.frame(species = taxa)
for (label in names(results)) {
  sp <- results[[label]]$species
  area_table[[label]] <- sp$area_km2[match(taxa, sp$species)]
}
area_table
```

    ##      species Richness Representation
    ## 1 generalist       12             12
    ## 2      grass       12              6
    ## 3     clover       12              6
    ## 4     orchid       12              6
    ## 5      sedge        0              6
    ## 6       reed        0              3
    ## 7       rush        0              3

Richness first puts 4 of 7 species above 2 km². Representation first
puts 7 above that cutoff. Look at the 5 km² column before choosing a
plan. An allocation designed around a lower target may perform
differently at a higher one.

Sørensen and Jaccard values are median dissimilarities for selected
cells sharing an edge. Diagonals do not count. A value of zero means the
median pair has identical composition, even if a few boundaries separate
very different communities. Check `pairs` because plan geometry affects
which neighbours are compared. Two empty cells are counted in
`empty_pairs` and excluded. With no usable pairs, turnover is undefined
(`NA`).

Both plans have zero median turnover here. In the representation plan,
the three patches are separated by unselected cells. Every adjacent pair
within a patch has the same species, so the metric misses the
differences between patches. The species table captures those
differences.

## Compare with a random allocation

Draw 12 distinct cells without replacement, then choose meadow or
wetland with equal probability for each. This reference preserves total
area but allows the habitat mix and spatial pattern to vary.

``` r

set.seed(42)
random_scores <- replicate(99, {
  plan <- data.frame(cell = sample(ids, budget),
                     scenario = sample(names(paths), budget, replace = TRUE))
  metrics(evaluate(plan))$above_2_pct
})
round(quantile(random_scores, c(0.05, 0.5, 0.95)), 1)
```

    ##   5%  50%  95% 
    ## 27.1 57.1 85.7

The median random plan exceeds the target for 57.1% of the species. This
comparison describes the chosen randomisation. It cannot establish a
causal effect of restoration. If costs, habitat quotas or eligibility
vary, enforce the same constraints in all three approaches.

## Apply the comparison to your own plans

1.  Audit each scenario with the workflow in
    [`vignette("how_to_use", package = "SpeciesPoolR")`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/articles/how_to_use.md).
    Use
    [`select_projection_paths()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/select_projection_paths.md)
    to obtain named vectors of binary files. Resolve failures and
    document exclusions before fixing the common species set.
2.  Check that the rasters share their extent, resolution and coordinate
    system. Keep the original cell numbers. Use an equal-area grid for a
    single cell-area value.
3.  Supply a CSV per plan with columns `cell` and `scenario`. Match the
    scenario labels exactly to the names in the index. Omit unselected
    cells.
4.  Save the species-level table alongside the summary so readers can
    check which species gained or lost predicted area.

``` r

study_db <- "restoration.sqlite"
build_pool_index(list(meadow = meadow_paths, wetland = wetland_paths), study_db)
allocation <- read.csv("plan.csv")
study <- summarise_pool(study_db, allocation, cell_area_km2 = 0.04,
                        thresholds_km2 = c(10, 500))
transform(study$thresholds, percent = 100 * proportion)
write.csv(study$species, "species-areas.csv", row.names = FALSE)
```

For 200 m squares, each cell covers 0.04 km². Exceeding 10 and 500 km²
requires at least 251 and 12,501 cells respectively. These are
illustrative area criteria. Predicted suitable area alone cannot
establish population persistence or conservation status.
