# Run a file-backed SpeciesPoolR diversity workflow

Creates and runs a `targets` pipeline for a current-condition
biodiversity analysis. The generated pipeline cleans and scopes taxa,
counts and downloads GBIF occurrences, fits one model per species,
writes reason-coded projection status markers, validates the complete
projection set, and calculates richness, range-size rarity, and
group-specific phylogenetic diversity.

## Usage

``` r
run_workflow(
  file_path,
  predictors,
  country = NULL,
  shapefile = NULL,
  filter = NULL,
  groups = .workflow_terrestrial_groups,
  terrestrial_only = TRUE,
  species_per_group = Inf,
  minimum_count = 7L,
  minimum_records = 7L,
  minimum_projected_species = 2L,
  minimum_pd_groups = 1L,
  dist = 500,
  limit = 5000L,
  retries = 5L,
  categorical = "Landuse",
  output_dir = file.path("Results", "speciespoolr_workflow"),
  script = "_targets.R",
  store = "_targets",
  workers = 2L,
  gbif_workers = min(2L, workers),
  reduce_workers = 1L,
  seed = 20260830L,
  tree_index = 1L,
  projection_blocks_in_memory = 16L,
  metric_chunk_size = 50L,
  pd_max_cells_per_block = 20000L,
  error = "null",
  plot = TRUE,
  run = TRUE
)
```

## Arguments

- file_path:

  CSV or XLSX taxon file. A table already returned by
  [`Clean_Taxa()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/Clean_Taxa.md)
  is preferred. A simpler file with a case-insensitive `Species` column
  is cleaned automatically.

- predictors:

  Character vector of current-condition raster paths. Every layer must
  share a common geometry. Supply categorical layer names through
  `categorical`.

- country:

  Two-letter country code used for GBIF queries. Supply exactly one of
  `country` and `shapefile`.

- shapefile:

  Optional vector-file path used as the GBIF query extent. Supply
  exactly one of `country` and `shapefile`.

- filter:

  Optional unquoted or
  [`quote()`](https://rdrr.io/r/base/substitute.html)d expression
  evaluated on the cleaned taxon table after `rtrees_group` has been
  added. Taxonomic column names are lower case.

- groups:

  rtrees groups retained in the analysis. The default contains the seven
  groups used by the terrestrial diversity pilot.

- terrestrial_only:

  If `TRUE` (default), exclude fish, sharks and rays, marine mammals,
  sirenians, and pinnipeds. This is appropriate for a terrestrial
  predictor stack. Set `FALSE` only with predictors and a domain
  suitable for the additional taxa.

- species_per_group:

  Number of candidates selected systematically across the GBIF-count
  distribution within each group. `Inf` (default) retains all eligible
  species. A value such as `6L` creates a balanced pilot.

- minimum_count:

  Minimum regional GBIF count required before selection.

- minimum_records:

  Minimum valid, unique downloaded occurrences required for model
  fitting.

- minimum_projected_species:

  Minimum successfully projected species required before calculating
  metrics.

- minimum_pd_groups:

  Minimum rtrees groups with at least two projected species required for
  PD.

- dist:

  Buffer distance around occurrences in metres.

- limit:

  Maximum number of occurrence records downloaded per species.

- retries:

  Maximum GBIF download attempts per species.

- categorical:

  Character vector naming categorical predictor layers.

- output_dir:

  Root directory for projections, metrics, and audit files.

- script:

  Path of the generated targets script. Existing content at this path is
  replaced by
  [`targets::tar_helper()`](https://docs.ropensci.org/targets/reference/tar_helper.html).

- store:

  Dedicated targets data store for this workflow.

- workers:

  Number of compute workers.

- gbif_workers:

  Number of GBIF download workers.

- reduce_workers:

  Number of raster-reduction workers.

- seed:

  Reproducible targets seed used for background sampling and other
  stochastic work.

- tree_index:

  One-based posterior tree selected for rtrees groups that provide
  multiple megatrees.

- projection_blocks_in_memory:

  Memory-control value passed to
  [`PredictSuitability()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/PredictSuitability.md).
  Larger values request smaller processing blocks.

- metric_chunk_size:

  Maximum number of species files opened in one richness or range-rarity
  reduction group.

- pd_max_cells_per_block:

  Maximum raster cells processed in one PD block.

- error:

  Global targets error mode. The default, `"null"`, permits the explicit
  status and audit targets to record branch exclusions.

- plot:

  If `TRUE`, open
  [`targets::tar_visnetwork()`](https://docs.ropensci.org/targets/reference/tar_visnetwork.html)
  after the run.

- run:

  Set to `FALSE` to write the script for inspection without launching
  workers, downloading records or plotting the pipeline.

## Value

Invisibly, a list containing `script`, `store`, and `output_dir`.

## Details

The workflow follows the bounded-memory design used for large
SpeciesPoolR analyses: successful species branches write one binary
GeoTIFF each; richness and rarity use tree reductions; PD reads raster
blocks into sparse matrices; and no complete cells-by-species raster
stack is materialized.

`rtrees` phylogenies are built separately for each supported group. Raw
PD values therefore retain the branch-length scale of their own group
tree and should not be summed or directly compared among groups without
an explicit normalization step.

## Examples

``` r
script <- tempfile(fileext = ".R")
run_workflow("taxa.csv", "climate.tif", country = "DK", script = script, run = FALSE)
utils::head(readLines(script))
#> [1] "Sys.setenv(OMP_NUM_THREADS = \"1\", OPENBLAS_NUM_THREADS = \"1\", "    
#> [2] "    MKL_NUM_THREADS = \"1\", VECLIB_MAXIMUM_THREADS = \"1\")"          
#> [3] "steps <- SpeciesPoolR::workflow_steps()"                               
#> [4] "controller_compute <- crew::crew_controller_local(name = \"compute\", "
#> [5] "    workers = 2L, tasks_max = 50L)"                                    
#> [6] "controller_gbif <- crew::crew_controller_local(name = \"gbif\", "      
unlink(script)
```
