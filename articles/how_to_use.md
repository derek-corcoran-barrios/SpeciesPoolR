# How to use SpeciesPoolR

## Overview

For a single species, start with
[`vignette("simple-sdm", package = "SpeciesPoolR")`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/articles/simple-sdm.md).
It runs offline and needs no input files.

SpeciesPoolR creates spatial species pools from taxonomic data, GBIF
occurrences, environmental predictors, and explicit dispersal
assumptions. The current large-analysis workflow keeps one binary raster
per projected species and calculates biodiversity metrics without
loading the full cells-by-species stack into memory.

The small example runs during the build. The remaining workflow
templates require your own files and access to external services. They
follow the multi-group pilot.

1.  define the taxonomic and environmental scope;
2.  count and download occurrences;
3.  fit and project one model per species;
4.  record and audit branch outcomes;
5.  select a complete, comparable projection set;
6.  calculate richness and range-size rarity; and
7.  build, audit, and apply one `rtrees` phylogeny per taxonomic group.

The examples are deliberately explicit about validation. A model or
projection failure is not a biological absence and must not be
represented by an all-zero raster.

## Installation

``` r

install.packages("remotes")

remotes::install_github(
  "derek-corcoran-barrios/SpeciesPoolR",
  ref = "main",
  build_vignettes = TRUE,
  dependencies = TRUE
)
```

The group-specific phylogenetic workflow uses `ape`, `rtrees` and
`megatrees`. The command above requests the suggested packages as well.

Load the packages used interactively in this vignette:

``` r

library(SpeciesPoolR)
library(dplyr)
library(terra)
library(targets)
```

## Explore a small species pool

A species pool is the set of species that could occur in a place under a
given habitat scenario. To compare habitat plans, keep the individual
predictions. A richness map alone cannot tell you which species two
cells share.

This example runs offline. Each file represents one species on a
two-by-two grid of 200 m squares. Cell numbers start at the upper left
and run across each row.

``` r

library(SpeciesPoolR)
write_grid <- function(values) {
  r <- terra::rast(nrows = 2, ncols = 2, xmin = 500000, xmax = 500400,
                   ymin = 6200000, ymax = 6200400, crs = "EPSG:25832",
                   vals = values)
  path <- tempfile(fileext = ".tif")
  terra::writeRaster(r, path)
  path
}

paths <- list(
  meadow = c(clover = write_grid(c(1, 1, 0, 0)),
             willow = write_grid(c(0, 1, 0, 0))),
  marsh = c(clover = write_grid(c(0, 0, 0, 0)),
            willow = write_grid(c(1, 0, 1, 1)))
)
db <- tempfile(fileext = ".sqlite")
build_pool_index(paths, db)
plan <- data.frame(cell = 1:3, scenario = c("meadow", "meadow", "marsh"))
query_pool(db, plan)
#>   cell scenario species
#> 1    1   meadow  clover
#> 2    2   meadow  clover
#> 3    2   meadow  willow
#> 4    3    marsh  willow
result <- summarise_pool(db, plan, cell_area_km2 = 0.04, thresholds_km2 = 0.04)
result$species
#>   species cells area_km2
#> 1  clover     2     0.08
#> 2  willow     2     0.08
result$turnover
#>   pairs empty_pairs  sorensen jaccard
#> 1     2           0 0.6666667    0.75
```

Each species occupies two selected cells, or 0.08 km². Cells 1 and 2
share clover. Cells 1 and 3 share no species. The diagonal pair 2 and 3
does not count. Change the plan and reuse the same database to test
another allocation.

### Evaluate a restoration plan

For an offline comparison of equal-budget restoration plans and 99
random allocations, see
[`vignette("prioritisation", package = "SpeciesPoolR")`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/articles/prioritisation.md).

For real projections, run
[`select_projection_paths()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/select_projection_paths.md)
separately for each scenario after auditing failures. Pass those named
vectors as `list(meadow = meadow_paths, marsh = marsh_paths)`. Use
exactly the same species in every scenario so the denominator stays
comparable. Rebuild the index when a prediction changes. A plan must
refer to the same grid, including its extent, resolution and coordinate
system.

``` r

result$thresholds
#>   threshold_km2 proportion
#> 1          0.04          1
result$cells
#>   cell scenario richness
#> 1    1   meadow        1
#> 2    2   meadow        2
#> 3    3    marsh        1

alternative <- transform(plan, scenario = "marsh")
second <- summarise_pool(db, alternative, 0.04, 0.04)
second$thresholds
#>   threshold_km2 proportion
#> 1          0.04        0.5
second$cells
#>   cell scenario richness
#> 1    1    marsh        1
#> 2    2    marsh        0
#> 3    3    marsh        1
```

The alternative has no clover, so only half the indexed species exceed
0.04 km². A valid empty cell has richness zero. If even one prediction
is missing for a selected cell, the query stops. Use an equal-area grid
and supply the area of one cell in km². The default cutoffs of 10 and
500 km² are strict. At 0.04 km² per cell a species needs 251 or 12,501
cells, respectively. These are model-based comparisons of selected
habitat. They cannot establish persistence or a formal Red List
category.

The turnover table reports one minus the median similarity for each
index. For richness values *a* and *b* and *c* shared species, Sørensen
similarity is *2c/(a+b)* and Jaccard similarity is *c/(a+b−c)*. A pair
with one empty cell has zero similarity. Pairs with two empty cells are
reported separately and omitted from the medians.

The SQLite file stores presences under a scenario, cell and species
index.
[`query_pool()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/build_pool_index.md)
materialises every matching presence. For large selections use
[`summarise_pool()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/build_pool_index.md),
which returns counts per cell and species and computes medians from a
vector of neighbouring pairs. The database can be large for widespread
species. Keep it on a local disk and restrict access if the predictions
concern sensitive taxa.

## Input data

### Taxonomic table

[`run_workflow()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/run_workflow.md)
accepts a CSV or XLSX taxon file. For a large analysis, first create and
retain the output of
[`Clean_Taxa()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/Clean_Taxa.md)
so GBIF taxonomic resolution does not need to be repeated every time the
target graph changes.

The cleaned table should contain these lower-case columns:

- `species`;
- `genus`;
- `family`;
- `kingdom`;
- `class`;
- `order`; and
- `gbif_speciesKey`.

``` r

taxa <- SpeciesPoolR::get_data("Clean_Taxa.csv")

required <- c(
  "species",
  "genus",
  "family",
  "kingdom",
  "class",
  "order",
  "gbif_speciesKey"
)
stopifnot(all(required %in% names(taxa)))
```

For a simpler input file containing a `Species` column:

``` r

raw_taxa <- SpeciesPoolR::get_data("Species_List.csv")
taxa <- SpeciesPoolR::Clean_Taxa(raw_taxa$Species)
readr::write_csv(taxa, "Clean_Taxa.csv")
```

### Study area

Use either a two-letter country code or a vector file. The GBIF count
and occurrence functions require exactly one of them.

``` r

country <- "DK"
study_area_file <- NULL
```

When a vector file is used, SpeciesPoolR queries the bounding rectangle
of that geometry. For coastal or island regions, a GBIF country code is
often a closer match to the intended area.

### Environmental predictors

Predictors may combine categorical and continuous raster layers. All
files must describe the same model domain and have compatible geometry.

``` r

current_predictors <- readRDS(
  "Predictors/current_predictor_paths.rds"
)
stopifnot(all(file.exists(current_predictors)))

predictor_stack <- terra::rast(current_predictors)
predictor_stack
```

In the examples below, the categorical layer is called `Landuse` and the
other layers are continuous climate predictors.

## Define taxonomic and environmental scope

### rtrees-supported taxa

[`classify_rtrees_group()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/classify_rtrees_group.md)
assigns the exact labels expected by
[`rtrees::get_tree()`](https://daijiang.github.io/rtrees/reference/get_tree.html):

``` r

taxa$rtrees_group <- SpeciesPoolR::classify_rtrees_group(taxa)

taxa |>
  count(rtrees_group, sort = TRUE)
```

The possible non-missing groups are:

- `plant`;
- `bird`;
- `mammal`;
- `amphibian`;
- `reptile`;
- `fish`;
- `shark_ray`;
- `bee`; and
- `butterfly`.

The `rtrees` reptile megatree is restricted to Squamata. Species are
therefore classified as `reptile` only when their `class` or `order` is
`Squamata`. Turtles and crocodilians remain unsupported rather than
being forced into the wrong tree.

The equivalent filter can be applied while reading a cleaned table:

``` r

supported_taxa <- SpeciesPoolR::get_data(
  "Clean_Taxa.csv",
  filter = SpeciesPoolR::rtrees_supported_filter()
)
```

### Predictor-domain scope

Tree support alone does not determine whether a taxon can be modeled
with a particular predictor stack. For example, a fin whale is supported
by the mammal tree, but a terrestrial CHELSA plus land-use raster is not
a defensible environmental domain for that species.

The tested terrestrial pilot retained these groups:

``` r

terrestrial_groups <- c(
  "plant",
  "bird",
  "mammal",
  "amphibian",
  "reptile",
  "bee",
  "butterfly"
)
```

It also excluded marine mammal, sirenian, and pinniped families.
`run_workflow(terrestrial_only = TRUE)` applies both rules
automatically. Do not change this to `FALSE` unless the predictor stack
and mask represent the additional aquatic environment.

## Count and select candidates

[`count_presences_simple()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/count_presences_simple.md)
makes one regional GBIF facet request and joins counts back to the
requested species keys. It avoids building a query whose size grows with
the number of candidate taxa.

``` r

counts <- SpeciesPoolR::count_presences_simple(
  taxa,
  country = country,
  retries = 5L,
  verbose = TRUE
)

eligible_taxa <- taxa |>
  inner_join(
    counts |>
      select(species, N) |>
      distinct(species, .keep_all = TRUE),
    by = "species"
  ) |>
  filter(
    rtrees_group %in% terrestrial_groups,
    is.finite(N),
    N >= 20L
  )
```

A balanced pilot should not simply take the six commonest species in
each group. The tested workflow orders candidates by regional GBIF count
and selects evenly spaced ranks, thereby sampling uncommon,
intermediate, and common taxa reproducibly. The public
[`run_workflow()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/run_workflow.md)
performs that systematic selection when `species_per_group` is finite.

## Download and validate occurrences

Download one species per target branch so temporary GBIF failures can be
retried independently.

``` r

presences <- SpeciesPoolR::get_presences(
  "Natrix natrix",
  country = country,
  limit = 5000L
)
```

At minimum, verify:

- exact agreement with the expected species name;
- non-missing family and genus;
- finite longitude and latitude inside valid bounds;
- unique species-coordinate combinations; and
- enough records after validation.

[`filter_valid_presences()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/filter_valid_presences.md)
performs general coordinate and duplicate checks. In a branched
workflow, also compare every result to the expected branch species and
record rejected branches in a presence audit.

``` r

valid <- SpeciesPoolR::filter_valid_presences(presences)[[1L]]

valid <- valid |>
  filter(
    species == "Natrix natrix",
    !is.na(family),
    !is.na(genus)
  )

stopifnot(nrow(valid) >= 7L)
```

## Fit and project species models

### Fit once from current predictors

[`FitSpeciesModels()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/FitSpeciesModels.md)
samples current environmental values at presence and background
locations and fits `maxnet` models. Keep fitting separate from
projection so the same fitted model is used for current and scenario
conditions.

``` r

models <- SpeciesPoolR::FitSpeciesModels(
  valid,
  file = current_predictors,
  categorical = "Landuse"
)
```

In a dynamic branch, `models` should be a one-element named list. A
`NULL` element is a recorded `model_failed` outcome, not a zero
distribution.

### Project, assess, mask, and threshold

The order matters:

``` r

species <- names(models)[[1L]]

complete_presences <- SpeciesPoolR::SampleEnv(
  DF = valid,
  file = current_predictors,
  categorical = "Landuse",
  type = "pres"
)

suitability <- SpeciesPoolR::PredictSuitability(
  Models = models,
  file = current_predictors,
  categorical = "Landuse",
  blocks_in_memory = 16L
)

thresholds <- SpeciesPoolR::create_thresholds(
  Model = suitability,
  reference = valid
)

assessment <- SpeciesPoolR::assess_projection_status(
  suitability = suitability,
  thresholds = thresholds,
  species = species,
  scenario = "current",
  threshold = "Thres_95",
  complete_presence_records = nrow(complete_presences),
  minimum_complete_presences = 7L
)

stopifnot(assessment$status == "projected")

buffer <- SpeciesPoolR::make_buffer(valid, dist = 500)
masked <- SpeciesPoolR::mask_suitability(
  Model = suitability,
  Mask = buffer
)
binary <- SpeciesPoolR::threshold_suitability(
  Model = masked,
  Thresholds = thresholds,
  threshold = "Thres_95"
)
```

[`mask_suitability()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/mask_suitability.md)
writes real zeros outside the species buffer while preserving
predictor-domain `NA` cells.
[`threshold_suitability()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/threshold_suitability.md)
then produces the binary raster used by all three diversity metrics.

## Status records and projection audits

Each per-species branch should return products plus one standardized
status CSV.

``` r

status <- SpeciesPoolR::projection_status_record(
  species = species,
  scenario = "current",
  status = "projected",
  binary_path = "Results/species_binary.tif",
  threshold_path = "Results/species_threshold.rds",
  summary_path = "Results/species_summary.csv",
  finite_cells = assessment$finite_cells,
  complete_presence_records = nrow(complete_presences)
)

SpeciesPoolR::write_projection_status(
  status,
  "Results/species_status.csv"
)
```

The controlled vocabulary is available from:

``` r

SpeciesPoolR::projection_status_levels()
SpeciesPoolR::projection_terminal_statuses()
```

Terminal statuses describe reason-coded scientific exclusions.
`prediction_error`, `model_branch_missing`, and `projection_missing` are
unresolved and should stop metric calculation.

Aggregate the model and projection information before opening any
species rasters:

``` r

model_audit <- SpeciesPoolR::summarise_model_branches(model_branches)
statuses <- SpeciesPoolR::read_projection_status(status_files)

projection_audit <- SpeciesPoolR::make_projection_audit(
  valid_presences = valid_presences,
  model_audit = model_audit,
  current_summary = current_summary,
  scenarios = character(),
  projection_statuses = statuses
)

exclusions <- SpeciesPoolR::projection_exclusions(
  projection_audit
)

current_paths <- SpeciesPoolR::select_projection_paths(
  projection_summary = current_summary,
  model_audit = model_audit,
  scenario = "current",
  exclusions = exclusions
)
```

`current_paths` is a named character vector with one existing binary
raster for every successfully fitted, non-excluded species. Its names
are species names, which allows the rarity and PD functions to match
biological identities instead of relying on list order.

## Species richness

For a small interactive example,
[`calc_richness()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_richness.md)
can sum an in-memory binary stack. For large analyses, use the
file-backed reduction:

``` r

richness <- SpeciesPoolR::sum_binary_files_tree(
  paths = current_paths,
  predictors = current_predictors,
  filename = "Results/metrics/Richness_all.tif",
  name = "Richness_all",
  chunk_size = 50L
)
```

At most `chunk_size` species rasters are opened for a first-level
partial sum. The output data type supports up to 65,534 species, which
is sufficient for a planned 40,000-species analysis. Disk throughput and
the number of projected occupied cells, rather than summation
arithmetic, are likely to be the limiting factors at that scale.

## Range-size rarity

The file-backed range-rarity implementation uses the predicted current
range of each species, not its GBIF record count.

For species $`i`$, the current range area is

``` math
A_i = \sum_j B_{ij}a_j,
```

where $`B_{ij}`$ is binary presence in cell $`j`$ and $`a_j`$ is cell
area in square kilometres. The species weight is $`w_i = 1/A_i`$ for a
positive range.

``` r

range_weights <- SpeciesPoolR::calc_range_weights_files(
  paths = current_paths,
  template = current_predictors,
  unit = "km2",
  align = "error",
  verbose = TRUE
)

readr::write_csv(
  range_weights,
  "Results/audits/range_weights.csv"
)
```

Use square kilometres for longitude/latitude rasters. Raw cell counts
are only an area measure on a suitable equal-area grid.

``` r

range_rarity <- SpeciesPoolR::calc_range_rarity_files(
  paths = current_paths,
  Weights = range_weights,
  template = current_predictors,
  filename = "Results/metrics/RangeRarity_all.tif",
  name = "RangeRarity_all",
  output = "cell_contribution",
  chunk_size = 50L,
  align = "error",
  verbose = TRUE
)
```

`output = "cell_contribution"` multiplies range-rarity density by cell
area. Each positive-range species then contributes one across its
current range, so:

``` r

positive_ranges <- sum(
  is.finite(range_weights$range_size) &
    range_weights$range_size > 0
)

total_contribution <- terra::global(
  range_rarity,
  "sum",
  na.rm = TRUE
)[[1L]]

difference <- total_contribution - positive_ranges
stopifnot(
  abs(difference) <= 1e-6 * max(1, positive_ranges)
)
```

Calculate these weights once from current conditions and reuse them
unchanged for all scenarios.

## Phylogenetic diversity

### Build one tree per group

Do not combine species from several rtrees megatrees into one call.
Subset the projected taxa and binary paths by `rtrees_group`:

``` r

projected_taxa <- selected_taxa |>
  filter(species %in% names(current_paths)) |>
  mutate(
    binary_path = unname(
      current_paths[match(species, names(current_paths))]
    )
  )

group <- "reptile"
group_taxa <- projected_taxa |>
  filter(rtrees_group == group)

group_paths <- stats::setNames(
  group_taxa$binary_path,
  group_taxa$species
)
```

At least two projected species are required to build a tree and
calculate informative `include_root = FALSE` PD.

``` r

tree <- SpeciesPoolR::build_rtrees_tree(
  species = group_taxa |>
    select(species, genus, family),
  group = group,
  tree_index = 1L,
  scenario = "at_basal_node",
  show_grafted = FALSE,
  progress = "none"
)
```

For posterior megatree collections, `tree_index` selects one
reproducible tree before grafting species. A one-worker tree queue is
recommended because loading several large reference trees concurrently
can waste memory.

### Audit tree coverage

``` r

coverage <- SpeciesPoolR::audit_tree_coverage(
  species = group_taxa$species,
  Tree = tree,
  group = group
)

if (any(!coverage$matched)) {
  stop(
    "Tree coverage is incomplete: ",
    paste(coverage$species[!coverage$matched], collapse = ", ")
  )
}
```

Run this audit before PD rather than using `unmatched = "drop"`
silently. Dropping is available for an explicitly justified analysis,
but `"error"` is the safe default.

### Calculate file-backed PD

``` r

pd <- SpeciesPoolR::calc_pd_files(
  paths = group_paths,
  Tree = tree,
  template = current_predictors,
  filename = file.path(
    "Results",
    "metrics",
    paste0("PD_", group, ".tif")
  ),
  name = paste0("PD_", group),
  include_root = FALSE,
  unmatched = "error",
  align = "error",
  max_cells_per_block = 20000L,
  verbose = TRUE
)
```

[`calc_pd_files()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_pd_files.md)
reads binary rasters in spatial blocks and represents both cell
assemblages and tree edges sparsely. The complete cells-by-species
matrix is not retained in memory.

With `include_root = FALSE`, empty and one-species cells have PD zero.
For two or more species, the result is the branch length of the minimal
subtree connecting the species present in that cell.

### Do not sum raw PD across groups

Each group-specific PD raster is expressed in the branch-length units of
its own selected megatree. Those scales are not guaranteed to be
comparable among plants, birds, mammals, amphibians, Squamata, bees, and
butterflies.

Keep the group rasters separate for interpretation. If a cross-group
composite is scientifically necessary, define the normalization first,
for example relative to the maximum attainable PD within each group, and
document that choice.

## Run the complete current-condition pipeline

To inspect a pipeline first, supply `run = FALSE` in the call below.
This writes the script at the specified path without executing it.
Choose a new path if you already have a targets script. Use
`targets::tar_manifest(script = result$script)` to inspect the
dependencies before launching the run.

[`run_workflow()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/run_workflow.md)
generates a dedicated targets script and executes it. This example
reproduces the structure of the validated diversity pilot:

``` r

result <- SpeciesPoolR::run_workflow(
  file_path = "Clean_Taxa.csv",
  predictors = readRDS(
    "Predictors/current_predictor_paths.rds"
  ),
  country = "DK",
  groups = c(
    "plant",
    "bird",
    "mammal",
    "amphibian",
    "reptile",
    "bee",
    "butterfly"
  ),
  terrestrial_only = TRUE,
  species_per_group = 6L,
  minimum_count = 20L,
  minimum_records = 7L,
  minimum_projected_species = 30L,
  minimum_pd_groups = 5L,
  dist = 500,
  limit = 5000L,
  retries = 5L,
  categorical = "Landuse",
  workers = 6L,
  gbif_workers = 2L,
  reduce_workers = 2L,
  seed = 20260830L,
  projection_blocks_in_memory = 16L,
  metric_chunk_size = 20L,
  pd_max_cells_per_block = 100000L,
  script = "_TargetsDiversityPilot.R",
  store = "_targets_diversity_pilot",
  output_dir = file.path("Results", "diversity_pilot")
)
```

The generated script is overwritten when
[`run_workflow()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/run_workflow.md)
is called with the same `script` path. Keep manual project-specific
changes in a separate targets script, or commit the generated script
before adapting it.

Use the same script and store in every targets command:

``` r

targets::tar_visnetwork(
  script = "_TargetsDiversityPilot.R",
  store = "_targets_diversity_pilot"
)

targets::tar_meta(
  store = "_targets_diversity_pilot",
  fields = c(name, error, warnings),
  complete_only = FALSE
)
```

## Interpreting the audit products

The workflow writes:

- `selected_taxa.csv`: deterministic candidates and group membership;
- `selection_audit.csv`: eligible and selected counts by group;
- `presence_audit.csv`: download and validation outcomes;
- `projection_audit.csv`: model and projection status by species;
- `range_weights.csv`: current range area and inverse-area weight;
- `tree_coverage.csv`: requested species matched to group tree tips;
- `pd_group_stats.csv`: basic summaries for each PD raster; and
- `workflow_audit.csv`: final invariants and species counts.

Inspect failures before interpreting maps:

``` r

projection_audit <- readr::read_csv(
  "Results/diversity_pilot/audits/projection_audit.csv",
  show_col_types = FALSE
)

projection_audit |>
  count(status, sort = TRUE)

projection_audit |>
  filter(status != "projected") |>
  select(any_of(c("species", "rtrees_group", "status", "reason")))
```

The number of selected candidates, valid occurrence datasets, successful
models, and projected species will usually decrease at successive
stages. That is acceptable when every loss has a recorded reason and the
final projection set is complete after justified terminal exclusions.

## Scenario comparisons

The convenience workflow above establishes the current-condition
baseline. A comparable scenario pipeline should preserve the following
quantities:

- fitted species models;
- current occurrence-calibrated thresholds;
- species dispersal buffers, unless the scenario explicitly changes
  dispersal; and
- current range-size rarity weights.

Only the predictor values and resulting binary occupancy should change
among scenarios. Use
[`load_one_scenario()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/load_one_scenario.md)
in a
[`geotargets::tar_terra_rast()`](https://docs.ropensci.org/geotargets/reference/tar_terra_rast.html)
branch so categorical metadata is preserved. Then use
[`make_projection_audit()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/make_projection_audit.md)
and
[`select_projection_paths()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/select_projection_paths.md)
separately for each scenario before calculating metrics.

All scenario binary rasters must match the selected comparison template.
The file-backed metric functions default to `align = "error"` so a
geometry mistake cannot be hidden by automatic resampling. When
alignment is scientifically justified, use nearest-neighbor alignment
for binary rasters and document why it was needed.

## Plotting outputs

Use `terra` methods explicitly after reading a target or GeoTIFF:

``` r

rarity <- terra::rast(
  "Results/diversity_pilot/metrics/RangeRarity_all.tif"
)

terra::plot(
  rarity,
  main = "Current range-rarity contribution"
)
```

If several richness rasters do not share geometry, do not combine them
directly with `terra::rast(files)`. First inspect
[`terra::crs()`](https://rspatial.github.io/terra/reference/crs.html),
[`terra::ext()`](https://rspatial.github.io/terra/reference/ext.html),
[`terra::res()`](https://rspatial.github.io/terra/reference/dimensions.html),
[`terra::origin()`](https://rspatial.github.io/terra/reference/origin.html),
and
[`terra::compareGeom()`](https://rspatial.github.io/terra/reference/compareGeom.html)
and resolve the upstream template mismatch.
