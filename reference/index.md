# Package index

## Build and inspect a workflow

- [`run_workflow()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/run_workflow.md)
  : Run a file-backed SpeciesPoolR diversity workflow
- [`workflow_steps()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/workflow_steps.md)
  : Access the functions used by generated targets scripts

## Query species pools and evaluate plans

- [`build_pool_index()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/build_pool_index.md)
  [`query_pool()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/build_pool_index.md)
  [`summarise_pool()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/build_pool_index.md)
  : Index and evaluate species pools across scenarios

## Prepare taxa and retrieve occurrences

- [`get_data()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/get_data.md)
  : Read in Data from a CSV or XLSX File
- [`Clean_Taxa()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/Clean_Taxa.md)
  : Clean taxa using Taxize and rgbif
- [`Clean_Taxa_Taxize()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/Clean_Taxa_Taxize.md)
  : Clean taxa using Taxize
- [`Clean_Taxa_rgbif()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/Clean_Taxa_rgbif.md)
  : Clean Taxa from GBIF
- [`count_presences()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/count_presences.md)
  : Unified interface for GBIF presence counts
- [`count_presences_simple()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/count_presences_simple.md)
  : Fast presence counts via GBIF facets
- [`count_presences_auth()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/count_presences_auth.md)
  : Reproducible presence counts via GBIF downloads (authenticated)
- [`get_presences()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/get_presences.md)
  : Get Occurrence Data for a Given Species List
- [`GetOccs()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/GetOccs.md)
  : Get occurrence data
- [`filter_valid_presences()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/filter_valid_presences.md)
  : Filter Valid Species Presences
- [`wkt_rect_ccw()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/wkt_rect_ccw.md)
  : Build a CCW WKT polygon from a shapefile (lon/lat)
- [`rtrees_supported_filter()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/rtrees_supported_filter.md)
  : Filter for Species Covered by rtrees Megatrees
- [`classify_rtrees_group()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/classify_rtrees_group.md)
  : Classify taxa into rtrees megatree groups

## Fit models and project scenarios

- [`make_buffer()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/make_buffer.md)
  : Build buffered occurrence geometries around species records
- [`Convex_20()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/Convex_20.md)
  : Convex_20
- [`SampleEnv()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/SampleEnv.md)
  : Sample Environmental Data for Species Presences or Background
  Locations
- [`FitSpeciesModels()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/FitSpeciesModels.md)
  : Fit Species Distribution Models
- [`ModelSpecies()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/ModelSpecies.md)
  : Fit a Species Distribution Model from Mixed Environmental Predictors
- [`PredictScenarios()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/PredictScenarios.md)
  : Predict Suitability Across a Collection of Land-Use Scenarios
- [`PredictSuitability()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/PredictSuitability.md)
  : Predict Habitat Suitability From Already-Fitted Models
- [`load_one_scenario()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/load_one_scenario.md)
  : Load a Single User-Supplied Scenario Raster
- [`load_scenario_collection()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/load_scenario_collection.md)
  : Load User-Supplied Scenario Rasters (All at Once, for Interactive
  Use)
- [`make_landuse_scenarios()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/make_landuse_scenarios.md)
  : Build Land-Use Scenario Rasters by Recoding a Category (Convenience
  Helper)
- [`create_thresholds()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/create_thresholds.md)
  : Create Prediction Thresholds for Species Distribution Models
- [`mask_suitability()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/mask_suitability.md)
  : Mask Suitability by a Dispersal Buffer, Preserving True No-Data
- [`mask_suitability_scenarios()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/mask_suitability_scenarios.md)
  : Mask Every Scenario's Suitability Stack by Per-Species Buffers
- [`mask_suitability_stack()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/mask_suitability_stack.md)
  : Mask a Multi-Species Suitability Stack by Per-Species Buffers
- [`threshold_suitability()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/threshold_suitability.md)
  : Threshold a Suitability Raster into Binary Presence/Absence
- [`threshold_suitability_scenarios()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/threshold_suitability_scenarios.md)
  : Threshold Every Scenario's Masked Suitability into Binary Presence

## Audit projections and select files

- [`assess_projection_status()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/assess_projection_status.md)
  : Assess a completed continuous projection and threshold
- [`make_projection_audit()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/make_projection_audit.md)
  : Build a complete projection audit
- [`projection_status_levels()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/projection_status_levels.md)
  : List recognized projection statuses
- [`projection_terminal_statuses()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/projection_terminal_statuses.md)
  : List terminal projection exclusions
- [`projection_status_record()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/projection_status_record.md)
  : Create one standardized projection-status record
- [`write_projection_status()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/write_projection_status.md)
  : Write a projection-status marker
- [`read_projection_status()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/read_projection_status.md)
  : Read projection-status markers
- [`projection_exclusions()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/projection_exclusions.md)
  : Derive terminal species exclusions from a projection audit
- [`select_projection_paths()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/select_projection_paths.md)
  : Validate and select binary projection paths
- [`summarise_model_branches()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/summarise_model_branches.md)
  : Summarize per-species model branches

## Measure richness and rarity

- [`calc_richness()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_richness.md)
  : Compute Species Richness
- [`calc_richness_scenarios()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_richness_scenarios.md)
  : Compute Richness Across a Collection of Scenarios
- [`sum_binary_files_tree()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/sum_binary_files_tree.md)
  : Sum many binary raster files with bounded memory
- [`calc_range_weights()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_range_weights.md)
  : Calculate Baseline Range-Size Rarity Weights
- [`calc_range_weights_files()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_range_weights_files.md)
  : Calculate baseline range-size weights from raster files
- [`calc_range_rarity()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_range_rarity.md)
  : Calculate Range-Size Rarity / Irreplaceability
- [`calc_range_rarity_files()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_range_rarity_files.md)
  : Calculate file-backed range-size rarity
- [`calc_range_rarity_scenarios()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_range_rarity_scenarios.md)
  : Calculate Range-Size Rarity Across Scenarios
- [`calc_rarity_weight()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_rarity_weight.md)
  : Calculate Rarity Weights for Species
- [`calc_rarity()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_rarity.md)
  : Calculate the Index of Relative Rarity for Species Assemblages
- [`calc_rarity_raster()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_rarity_raster.md)
  : Calculate the Index of Relative Rarity, Cell by Cell
- [`calc_rarity_scenarios()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_rarity_scenarios.md)
  : Calculate Rarity Across a Collection of Scenarios

## Measure phylogenetic diversity

- [`build_rtrees_tree()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/build_rtrees_tree.md)
  : Build one rtrees phylogeny
- [`audit_tree_coverage()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/audit_tree_coverage.md)
  : Audit species coverage in a phylogenetic tree
- [`generate_tree()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/generate_tree.md)
  : Generate a Phylogenetic Tree for a Species List
- [`calc_pd()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_pd.md)
  : Calculate Phylogenetic Diversity
- [`calc_pd_raster()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_pd_raster.md)
  : Calculate Phylogenetic Diversity, Cell by Cell
- [`calc_pd_files()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_pd_files.md)
  : Calculate file-backed phylogenetic diversity
- [`calc_pd_scenarios()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/calc_pd_scenarios.md)
  : Calculate Phylogenetic Diversity Across a Collection of Scenarios

## Work with habitat tables and export results

- [`generate_landuse_table()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/generate_landuse_table.md)
  : Generate a Land-Use Suitability Table
- [`generate_long_landuse_table()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/generate_long_landuse_table.md)
  : Generate and Transform a Land-Use Suitability Table
- [`make_final_presences()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/make_final_presences.md)
  : Filter Species Presences by Habitat Suitability
- [`export_final_presences()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/export_final_presences.md)
  : Export Final Species Presences to CSV Files
- [`GetLandusePresences()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/GetLandusePresences.md)
  : Get Landuse Presences
- [`export_pd()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/export_pd.md)
  : Export Phylogenetic Diversity to Cloud-Optimized GeoTIFF
- [`export_rarity()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/export_rarity.md)
  : Export Rarity to Cloud-Optimized GeoTIFF
- [`export_richness()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/export_richness.md)
  : Export Species Richness to Cloud-Optimized GeoTIFF
- [`write_cog()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/write_cog.md)
  : Write Cloud-Optimized GeoTIFF (COG)

## Example data

- [`Richness_Rar`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/Richness_Rar.md)
  : Species Richness and Rarity Data
- [`Richness_PD`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/Richness_PD.md)
  : Species Richness and Phylogenetic Diversity Data
