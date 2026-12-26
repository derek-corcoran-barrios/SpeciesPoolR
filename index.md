# SpeciesPoolR

SpeciesPoolR builds spatial species pools from occurrence records,
environmental predictors, dispersal buffers, and thresholded species
models. The file-backed workflow produces the following outputs.

- species richness;
- range-size rarity based on current-condition range area; and
- Faith’s phylogenetic diversity (PD) for each supported phylogenetic
  group.

The large-raster functions are designed for `targets` pipelines. Species
projections are stored as individual binary GeoTIFFs, richness and range
rarity are reduced in bounded-size trees, and PD reads raster blocks
into sparse matrices. This avoids constructing a complete
cells-by-species raster stack in memory.

## Choose a guide

After installation, open the guide that fits your question.

- [`vignette("simple-sdm", package = "SpeciesPoolR")`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/articles/simple-sdm.md)
  fits one species offline, maps suitability and compares three cutoffs.
- [`vignette("multi-group", package = "SpeciesPoolR")`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/articles/multi-group.md)
  fits four species, evaluates held-out spatial blocks and queries a
  shared SQLite pool. It includes optional local CSV and live GBIF
  examples.
- [`vignette("prioritisation", package = "SpeciesPoolR")`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/articles/prioritisation.md)
  uses one SQLite index to compare richness, species representation and
  turnover across restoration plans.
- [`vignette("how_to_use", package = "SpeciesPoolR")`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/articles/how_to_use.md)
  walks through the multi-species workflow, projection audits and
  diversity metrics.

## Installation

Install the package and its four vignettes from the main branch:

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

``` r

library(SpeciesPoolR)
library(targets)
library(terra)
```

# Explore a small species pool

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

# Why SpeciesPoolR?

Rare species are common in regional species lists and can contribute
disproportionately to ecological and conservation priorities \[Magurran
and Henderson 2003; Bregović et al. 2019; Schalkwyk et al. 2019\]. They
are also difficult to model with conventional species distribution
models because model reliability depends on the number, coverage, and
environmental representativeness of occurrences \[Proosdij et al. 2016;
Sampaio and Cavalcante 2023\].

SpeciesPoolR provides a reproducible framework for combining relatively
simple species models with explicit dispersal limits and
scenario-compatible environmental layers. The package does not turn
failed models or unusable projections into biological absences. Instead,
every projection branch can write a reason-coded status record, and the
complete set is audited before any biodiversity metric is calculated.

# How the packages fit together

Use `rgbif` to query GBIF directly, `maxnet` to fit an individual model,
and `terra` to process rasters. `targets` tracks dependencies between
pipeline steps. SpeciesPoolR connects these tools through a species and
scenario audit. This lets you trace a diversity estimate back to the
predictions included in it and compare plans using the same species set.

Before running a large workflow, add `run = FALSE` to the
[`run_workflow()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/run_workflow.md)
call below. This writes the script without contacting GBIF or launching
workers. Choose a new script path to protect any existing pipeline.

# Inputs

## Taxon file

Use a CSV or XLSX file containing scientific species names. A table
produced by
[`Clean_Taxa()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/Clean_Taxa.md)
is preferred because the workflow needs the lower-case columns
`species`, `genus`, `family`, `kingdom`, `class`, `order`, and
`gbif_speciesKey`. A simpler file containing `Species` is accepted by
[`run_workflow()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/run_workflow.md)
and cleaned automatically.

``` r

taxa <- SpeciesPoolR::get_data("Clean_Taxa.csv")
taxa$rtrees_group <- SpeciesPoolR::classify_rtrees_group(taxa)

taxa |>
  dplyr::count(rtrees_group, sort = TRUE)
```

## Study area

Supply either:

- a two-letter country code such as `"DK"`; or
- a vector file readable by
  [`terra::vect()`](https://rspatial.github.io/terra/reference/vect.html).

Country codes are preferable when they represent the intended area
because a rectangular vector-file query can include neighboring land or
sea.

## Predictor rasters

Supply one or more current-condition raster files with the same CRS,
extent, resolution, origin, and layer names expected by the fitted
models. Categorical predictors must be named explicitly, for example
`categorical = "Landuse"`.

For a mixed land-use and CHELSA workflow, a small RDS manifest can hold
the paths:

``` r

current_predictors <- readRDS(
  "Predictors/current_predictor_paths.rds"
)

stopifnot(
  length(current_predictors) >= 1L,
  all(file.exists(current_predictors))
)
```

# Taxonomic and environmental scope

[`rtrees_supported_filter()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/rtrees_supported_filter.md)
retains taxa for which `rtrees` supplies a megatree: plants, birds,
mammals, amphibians, Squamata, bony fish, sharks and rays, bees, and
butterflies. The reptile tree is Squamata-only; turtles and crocodilians
are deliberately not classified as `"reptile"`.

``` r

supported <- SpeciesPoolR::get_data(
  "Clean_Taxa.csv",
  filter = SpeciesPoolR::rtrees_supported_filter()
)

supported$rtrees_group <-
  SpeciesPoolR::classify_rtrees_group(supported)
```

Phylogenetic support is not the same as environmental-model support. A
terrestrial CHELSA plus land-use stack should not be used to model fish,
sharks and rays, cetaceans, sirenians, or pinnipeds.
[`run_workflow()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/run_workflow.md)
therefore defaults to seven terrestrial groups and
`terrestrial_only = TRUE`, which also removes marine mammals such as fin
whale. Set `terrestrial_only = FALSE` only when the predictor stack and
spatial domain are suitable for the additional taxa.

# Quick start: a balanced multi-group pilot

The following call mirrors the tested diversity pilot: six candidates
are selected systematically across the regional GBIF-count distribution
in each of seven groups, leaving room for invalid occurrence downloads
or failed models while aiming for at least 30 successful projections.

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
  categorical = "Landuse",
  workers = 6L,
  gbif_workers = 2L,
  reduce_workers = 2L,
  seed = 20260830L,
  script = "_TargetsDiversityPilot.R",
  store = "_targets_diversity_pilot",
  output_dir = file.path("Results", "diversity_pilot")
)
```

Always use the same `script` and `store` when inspecting or extending a
run:

``` r

targets::tar_visnetwork(
  script = "_TargetsDiversityPilot.R",
  store = "_targets_diversity_pilot"
)

targets::tar_outdated(
  script = "_TargetsDiversityPilot.R",
  store = "_targets_diversity_pilot"
)
```

# What the workflow validates

The generated pipeline separates recoverable computing failures from
terminal scientific exclusions.

1.  GBIF downloads are retried and validated by species name,
    coordinates, and unique locations.
2.  Model-fitting results are audited with
    [`summarise_model_branches()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/summarise_model_branches.md).
3.  Every projection branch writes a standardized status marker.
4.  [`make_projection_audit()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/make_projection_audit.md)
    combines expected species, models, summaries, and status markers.
5.  [`projection_exclusions()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/projection_exclusions.md)
    derives only reason-coded terminal exclusions.
6.  [`select_projection_paths()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/select_projection_paths.md)
    refuses to calculate metrics when a non-excluded projection or file
    is missing.

`"prediction_error"`, `"model_branch_missing"`, and
`"projection_missing"` remain unresolved failures and must be
investigated. An all-missing suitability surface is never replaced by a
zero raster, because that would turn a technical failure into apparent
biological absence.

``` r

audit <- targets::tar_read(
  Projection_audit,
  store = "_targets_diversity_pilot"
)

audit |>
  dplyr::count(status, sort = TRUE)
```

# File-backed diversity metrics

The following examples assume `current_paths` is a named character
vector of validated binary GeoTIFFs, with species names as vector names.
[`select_projection_paths()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/select_projection_paths.md)
returns exactly this structure.

## Richness

``` r

richness <- SpeciesPoolR::sum_binary_files_tree(
  paths = current_paths,
  predictors = current_predictors,
  filename = "Results/metrics/Richness_current.tif",
  name = "Richness_current",
  chunk_size = 50L
)
```

At most `chunk_size` species rasters are opened for any first-level
partial sum. The output is masked to the domain where all predictor
layers are non-missing.

## Range-size rarity

Range weights are calculated once from current-condition binary
projections. For longitude/latitude rasters, use square kilometres
rather than raw cell counts because cell area changes with latitude.

``` r

range_weights <- SpeciesPoolR::calc_range_weights_files(
  paths = current_paths,
  template = current_predictors,
  unit = "km2",
  align = "error"
)

range_rarity <- SpeciesPoolR::calc_range_rarity_files(
  paths = current_paths,
  Weights = range_weights,
  template = current_predictors,
  filename = "Results/metrics/RangeRarity_current.tif",
  name = "RangeRarity_current",
  output = "cell_contribution",
  chunk_size = 50L,
  align = "error"
)
```

With `output = "cell_contribution"`, each positive-range species
contributes a total of one across its current range. This gives a useful
numerical audit:

``` r

positive_ranges <- sum(
  is.finite(range_weights$range_size) &
    range_weights$range_size > 0
)

rarity_sum <- terra::global(
  range_rarity,
  fun = "sum",
  na.rm = TRUE
)[[1L]]

stopifnot(
  abs(rarity_sum - positive_ranges) <=
    1e-6 * max(1, positive_ranges)
)
```

When comparing scenarios, reuse these baseline weights unchanged.
Recalculating weights in each scenario changes both occupancy and the
definition of rarity, which prevents a clean comparison.

## Phylogenetic diversity

Build and audit one phylogeny per rtrees group. The paths passed to
[`calc_pd_files()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_pd_files.md)
must contain only the species belonging to that tree.

``` r

group <- "plant"
group_taxa <- projected_taxa |>
  dplyr::filter(rtrees_group == group)

group_paths <- stats::setNames(
  group_taxa$binary_path,
  group_taxa$species
)

tree <- SpeciesPoolR::build_rtrees_tree(
  species = group_taxa[, c("species", "genus", "family")],
  group = group,
  tree_index = 1L,
  scenario = "at_basal_node",
  show_grafted = FALSE
)

coverage <- SpeciesPoolR::audit_tree_coverage(
  species = group_taxa$species,
  Tree = tree,
  group = group
)
stopifnot(all(coverage$matched))

pd <- SpeciesPoolR::calc_pd_files(
  paths = group_paths,
  Tree = tree,
  template = current_predictors,
  filename = "Results/metrics/PD_plant.tif",
  name = "PD_plant",
  include_root = FALSE,
  unmatched = "error",
  align = "error",
  max_cells_per_block = 20000L
)
```

PD values are in the branch-length units of the selected tree. The
plant, bird, mammal, amphibian, Squamata, bee, and butterfly megatrees
do not necessarily share a directly comparable branch-length scale.
Interpret PD within group, or define and justify a normalization before
building any cross-group composite.

# Outputs

[`run_workflow()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/run_workflow.md)
writes three kinds of products below `output_dir`:

``` text
speciespoolr_workflow/
├── audits/
│   ├── selected_taxa.csv
│   ├── selection_audit.csv
│   ├── presence_audit.csv
│   ├── projection_audit.csv
│   ├── range_weights.csv
│   ├── tree_coverage.csv
│   ├── pd_group_stats.csv
│   └── workflow_audit.csv
├── metrics/
│   ├── Richness_all.tif
│   ├── Richness_<group>.tif
│   ├── RangeRarity_all.tif
│   ├── RangeRarity_<group>.tif
│   └── PD_<group>.tif
└── species_projections/
    └── current/
        ├── <species>_binary.tif
        ├── <species>_threshold.rds
        ├── <species>_summary.csv
        └── <species>_status.csv
```

Read and plot a metric with `terra` explicitly:

``` r

rarity <- terra::rast(
  "Results/diversity_pilot/metrics/RangeRarity_all.tif"
)
terra::plot(
  rarity,
  main = "Current range-rarity contribution"
)
```

# Scenario analyses

The convenience
[`run_workflow()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/run_workflow.md)
currently builds the audited current-condition baseline. For scenario
pipelines:

- fit models only once from the current predictors;
- calibrate thresholds only once from current predictions and observed
  occurrences;
- reuse the same buffers unless dispersal assumptions change;
- reuse current range-size weights for all range-rarity scenarios; and
- validate every scenario with the same expected species set before
  comparing richness, rarity, or PD.

The scenario helpers
[`load_one_scenario()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/load_one_scenario.md),
[`PredictSuitability()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/PredictSuitability.md),
[`mask_suitability()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/mask_suitability.md),
and
[`threshold_suitability()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/threshold_suitability.md)
support this pattern. Use
[`geotargets::tar_terra_rast()`](https://docs.ropensci.org/geotargets/reference/tar_terra_rast.html)
for categorical scenario rasters so category metadata survives the
target-store round trip.

# Support and contributions

See
[`vignette("how_to_use", package = "SpeciesPoolR")`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/articles/how_to_use.md)
for the full workflow. Report problems in [GitHub
Issues](https://github.com/derek-corcoran-barrios/SpeciesPoolR/issues).
See the [contribution
guide](https://derek-corcoran-barrios.github.io/SpeciesPoolR/CONTRIBUTING.md)
for testing instructions. Use `citation("SpeciesPoolR")` for the package
citation and cite the underlying occurrence downloads separately.

# References

Bregović, Petra, C. Fišer, and M. Zagmajster. 2019. “Contribution of
Rare and Common Species to Subterranean Species Richness Patterns.”
*Ecology and Evolution* 9: 11606–18.
<https://doi.org/10.1002/ece3.5604>.

Magurran, A., and P. Henderson. 2003. “Explaining the Excess of Rare
Species in Natural Species Abundance Distributions.” *Nature* 422:
714–16. <https://doi.org/10.1038/nature01547>.

Proosdij, A. V., M. Sosef, J. Wieringa, and N. Raes. 2016. “Minimum
Required Number of Specimen Records to Develop Accurate Species
Distribution Models.” *Ecography* 39: 542–52.
<https://doi.org/10.1111/ECOG.01509>.

Sampaio, A. C. G., and A. Cavalcante. 2023. “Accurate Species
Distribution Models: Minimum Required Number of Specimen Records in the
Caatinga Biome.” *Anais Da Academia Brasileira de Ciencias* 95 2:
e20201421. <https://doi.org/10.1590/0001-3765202320201421>.

Schalkwyk, J., J. Pryke, and M. Samways. 2019. “Contribution of Common
Vs. Rare Species to Species Diversity Patterns in Conservation
Corridors.” *Ecological Indicators*, ahead of print.
<https://doi.org/10.1016/J.ECOLIND.2019.05.014>.
