# From several species to a regional species pool

Two sites can have the same richness and very different assemblages.
Here we fit four species, keep part of the region out of the fit, and
look up the predicted pool at individual sites. The first example uses
simulated records and runs offline. The last section shows how to use a
local occurrence file or request current GBIF records.

## Prepare a small landscape

The single-species guide
[`vignette("simple-sdm", package = "SpeciesPoolR")`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/articles/simple-sdm.md)
explains the individual modelling steps. Here we use the example script
installed with SpeciesPoolR. It works in memory on small regional grids
and checks the SQLite results against the original binary rasters. For
larger projects see
[`vignette("how_to_use", package = "SpeciesPoolR")`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/articles/how_to_use.md).

``` r

library(SpeciesPoolR)
library(terra)
source(system.file("examples", "multi-group.R", package = "SpeciesPoolR",
                   mustWork = TRUE), local = TRUE)
set.seed(42)
env <- rast(ncols = 40, nrows = 40, nlyrs = 2, crs = "EPSG:3035",
            xmin = 4200000, xmax = 4400000, ymin = 3500000, ymax = 3700000)
xy <- xyFromCell(env, seq_len(ncell(env)))
east <- (xy[, 1] - xmin(env)) / (xmax(env) - xmin(env))
north <- (xy[, 2] - ymin(env)) / (ymax(env) - ymin(env))
values(env) <- cbind(east, north)
names(env) <- c("moisture", "canopy")
predictors <- tempfile(fileext = ".tif")
writeRaster(env, predictors, datatype = "FLT4S")
```

One predictor varies east to west, the other north to south. Give each
fictional species a different environmental preference. We draw 160
locations per species, then transform the cell centres to longitude and
latitude to mimic a typical occurrence table.

``` r

taxa <- data.frame(species = c("Plant A", "Plant B", "Bird A", "Bird B"),
                   group = c("plant", "plant", "bird", "bird"))
optima <- rbind(c(0.2, 0.3), c(0.7, 0.8), c(0.3, 0.7), c(0.8, 0.4))
simulate_records <- function(i) {
  w <- dnorm(east, optima[i, 1], 0.19) * dnorm(north, optima[i, 2], 0.19)
  sites <- sample.int(ncell(env), 160, prob = w)
  pts <- vect(xy[sites, ], type = "points", crs = crs(env))
  ll <- crds(project(pts, "EPSG:4326"))
  data.frame(species = taxa$species[i], decimalLongitude = ll[, 1],
             decimalLatitude = ll[, 2])
}
records <- do.call(rbind, lapply(seq_len(nrow(taxa)), simulate_records))
```

## Fit each species and check predictions

The example assigns whole 40 km blocks to four classes and reserves one
class for testing. It keeps one record per species in each complete
cell. All training cells form the background, including cells with
records. This assumes the entire study region is accessible to each
species. Choose a biologically defensible background for your
application.

For each species,
[`ModelSpecies()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/ModelSpecies.md)
fits a presence-background model and
[`PredictSuitability()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/PredictSuitability.md)
projects it. The default cutoff is the fifth percentile at training
occurrences. Test cells influence neither fitting nor threshold choice.
An unsuccessful projection stops the example.

``` r

out <- tempfile("regional-pool-")
fit <- run_multigroup(taxa, predictors, out, records = records)
diagnostics <- fit$audit[c("species", "train_cells", "test_cells",
                           "test_capture", "test_area_fraction",
                           "presence_background_auc")]
knitr::kable(diagnostics, digits = 2)
```

| species | train_cells | test_cells | test_capture | test_area_fraction | presence_background_auc |
|:---|---:|---:|---:|---:|---:|
| Plant A | 126 | 34 | 0.88 | 0.30 | 0.83 |
| Plant B | 122 | 38 | 0.92 | 0.37 | 0.82 |
| Bird A | 119 | 41 | 0.95 | 0.49 | 0.81 |
| Bird B | 124 | 36 | 0.94 | 0.40 | 0.82 |

Read test capture alongside the fraction of test area classified as
suitable. A model that selects every cell will capture every record. The
last column measures how often a test presence scores above a randomly
chosen test cell, with ties receiving half credit. Background cells can
contain presences. These diagnostics describe one spatial split. Nearby
blocks may still share conditions and sampling biases.

## Compare groups and inspect a cell

``` r

plot_groups <- function(fit, template) {
  old <- par(mfrow = c(1, 2))
  on.exit(par(old))
  for (group in c("plant", "bird")) {
    r <- setValues(template[[1]], NA_real_)
    r[fit$cells$cell] <- fit$cells[[paste0("richness_", group)]]
    plot(r, main = paste(group, "richness"), axes = FALSE, legend = FALSE,
         breaks = c(-0.5, 0.5, 1.5, 2.5), col = c("#EEEDE8", "#49AF99", "#163F62"))
  }
}
plot_groups(fit, env)
```

![Predicted richness for each group. The colour scale is shared. Grey,
teal and dark blue indicate zero, one and two
species.](multi-group_files/figure-html/groups-1.png)

Predicted richness for each group. The colour scale is shared. Grey,
teal and dark blue indicate zero, one and two species.

Find two cells with equal richness and the largest contrast in plant
counts.

``` r

by_total <- split(fit$cells, fit$cells$richness)
spread <- vapply(by_total, function(z) diff(range(z$richness_plant)), numeric(1))
same <- by_total[[which.max(spread)]]
pair <- same[c(which.max(same$richness_plant), which.min(same$richness_plant)), ]
pair[c("cell", "richness", "richness_plant", "richness_bird")]
```

    ##    cell richness richness_plant richness_bird
    ## 26   26        1              1             0
    ## 6     6        1              0             1

``` r

query_pool(fit$db, pair[c("cell", "scenario")])
```

    ##   cell scenario species
    ## 1    6  current  Bird A
    ## 2   26  current Plant B

[`query_pool()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/build_pool_index.md)
lists presences only. To retain empty cells and species with zero
selected area, use
[`summarise_pool()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/build_pool_index.md).
The grid has 5 km sides so each cell contributes 25 km². Here we
evaluate only held-out blocks.

``` r

plan <- fit$cells[fit$cells$test, c("cell", "scenario")]
evaluation <- summarise_pool(fit$db, plan, cell_area_km2 = fit$cell_area_km2)
evaluation$species
```

    ##   species cells area_km2
    ## 1 Plant A    96     2400
    ## 2 Plant B   119     2975
    ## 3  Bird A   158     3950
    ## 4  Bird B   128     3200

``` r

evaluation$turnover
```

    ##   pairs empty_pairs sorensen jaccard
    ## 1   552           0        0       0

## Use your own records or query GBIF

Use a small multilayer GeoTIFF with at least two continuous predictors,
masked outside your study area and projected to ETRS89 / LAEA Europe
(EPSG:3035). Include a CSV with `species` and `group` columns and a
second CSV with `species`, `decimalLongitude` and `decimalLatitude` in
WGS84. Match names exactly. The script requires at least 20 training and
five test cells per species as demonstration safeguards. Inspect the
spatial split and sampling effort before relying on any result.

``` r

my_taxa <- read.csv("taxa.csv")
my_records <- read.csv("occurrences.csv")
regional <- run_multigroup(my_taxa, "predictors.tif", "regional-output",
                           records = my_records)
```

Alternatively, the following optional call queries GBIF for two mammals
and two birds. Supply your own Danish predictor grid. Verify names and
species keys before running. The query is capped per species and may
return too few distinct locations. It deliberately runs only when you
request it. Use an empty, private location for the new output directory.

``` r

example_taxa <- data.frame(
  species = c("Meles meles", "Capreolus capreolus",
              "Phylloscopus sibillatrix", "Acrocephalus scirpaceus"),
  group = c("mammal", "mammal", "bird", "bird"),
  speciesKey = c(2433875, 5220126, 8128385, 2493118)
)
regional <- run_multigroup(example_taxa, "predictors.tif", "gbif-output",
                           live = TRUE, country = "DK", limit = 2000)
```

Live searches change over time. The script saves selected record fields
privately so you can inspect their provenance and coordinate
uncertainty. For a publication use a versioned download, respect
licences and sensitive localities, and [cite the GBIF
data](https://www.gbif.org/citation-guidelines). Review survey dates,
observation bias and the spatial resolution of every predictor. Here the
maps describe potential suitability without dispersal masks. They cannot
establish occupancy or population size.

The output includes `pool.sqlite`, `species.csv`, `cells.csv`, a
richness GeoTIFF and one binary GeoTIFF per species. To reopen an
existing analysis, use the original grid cell identifiers and the
scenario name `current`.

``` r

sites <- read.csv("regional-output/cells.csv")
query_pool("regional-output/pool.sqlite", head(sites[c("cell", "scenario")]))
```
