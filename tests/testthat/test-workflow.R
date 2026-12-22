test_that("workflow generation is inspectable offline", {
  script <- tempfile(fileext = ".R")
  on.exit(unlink(script))
  draft <- function(...) run_workflow("taxa.csv", "predictors.tif", country = "DK",
                                      script = script, run = FALSE, ...)
  expect_error(draft(workers = 0), "workers")
  expect_error(draft(groups = "other"), "Unsupported")
  expect_error(draft(groups = "fish"), "No groups")
  expect_error(draft(species_per_group = -Inf), "species_per_group")
  expect_error(draft(dist = 0), "dist")
  expect_error(run_workflow("x", "y"), "exactly one")
  result <- draft(filter = quote(kingdom == "Plantae"))
  expect_equal(result$script, script)
  code <- paste(readLines(script), collapse = " ")
  expect_match(code, "workflow_steps", fixed = TRUE)
  expect_match(code, "Plantae", fixed = TRUE)
  expect_match(code, "Workflow_audit_file", fixed = TRUE)
  expect_type(parse(script), "expression")
})

test_that("workflow scopes and samples cleaned taxa reproducibly", {
  file <- tempfile(fileext = ".csv")
  on.exit(unlink(file))
  x <- data.frame(species = c("A a", "A b", "A c", "A a", "A d"),
                  genus = "A", family = "Family", kingdom = "Plantae",
                  class = "Magnoliopsida", gbif_speciesKey = c(1, 2, 3, 1, NA))
  utils::write.csv(x, file, row.names = FALSE)
  steps <- workflow_steps()
  clean <- steps$prepare_taxa(file)
  expect_equal(nrow(clean), 4)
  plants <- steps$apply_scope(clean, "plant")
  expect_equal(nrow(plants), 3)
  plants$N <- c(5, 1, 10)
  expect_equal(steps$systematic_group_sample(plants, "plant")$N, c(1, 5, 10))
  expect_equal(steps$systematic_group_sample(plants, "plant", 2)$N, c(1, 10))
  index <- steps$species_file_index(c("A a", "A-a", "A a"))
  expect_equal(length(unique(index$species_id)), 2)
})

test_that("bad coordinates and failed downloads cannot inflate retained records", {
  x <- data.frame(species = c(rep("A a", 4), NA), family = "Family", genus = "A",
                  decimalLatitude = 55, decimalLongitude = c(1, 1, 2, 200, 4))
  valid <- filter_valid_presences(x)[[1]]
  expect_equal(nrow(valid), 2)
  expect_equal(nrow(make_buffer(valid, 100)), 2)
  expect_error(filter_valid_presences(list(NULL)), "No valid")
  steps <- workflow_steps()
  raw <- list(x, NULL)
  species <- c("A a", "A b")
  expect_warning(kept <- steps$validate_presence_branches(raw, species, 2), "Skipping")
  expect_equal(nrow(kept[[1]]), 2)
  audit <- steps$presence_audit(raw, species, kept, data.frame(species, rtrees_group = "plant"))
  expect_equal(audit$status, c("retained", "download_failed_or_empty"))
})

test_that("audits distinguish failures, missing products and projected species", {
  r <- terra::rast(nrows = 1, ncols = 3, vals = c(1, NA, 0))
  th <- data.frame(species = "A", Thres_95 = 0.5)
  ok <- assess_projection_status(r, th, "A")
  expect_equal(ok$status, "projected")
  expect_equal(ok$finite_cells, 2)
  expect_equal(assess_projection_status(r, th, "A", complete_presence_records = 1)$status,
               "insufficient_complete_presences")
  expect_equal(assess_projection_status(r * NA_real_, th, "A")$status, "no_finite_suitability")
  expect_equal(assess_projection_status(r, th, "B")$status, "non_finite_threshold")
  expect_error(projection_status_record("A", "current", "bad"), "Unknown")
  path <- tempfile(fileext = ".csv")
  on.exit(unlink(path))
  write_projection_status(ok, path)
  expect_error(write_projection_status(ok, path, FALSE), "exists")
  status <- read_projection_status(path)
  expect_equal(status$species, "A")
  models <- summarise_model_branches(list(list(A = 1), list(B = NULL)))
  expect_equal(models$model_ok, c(TRUE, FALSE))
  summary <- data.frame(species = "A", scenario = "current", binary_path = "a.tif")
  audit <- make_projection_audit(c("A", "B"), models, summary, projection_statuses = status)
  expect_equal(audit$status[order(audit$species)], c("projected", "model_failed"))
  missing <- make_projection_audit("A", models, projection_statuses = status)
  expect_equal(missing$status, "projection_missing")
  expect_equal(nrow(projection_exclusions(missing)), 0)
  expect_equal(select_projection_paths(summary, models, "current", require_files = FALSE),
               c(A = "a.tif"))
  expect_error(select_projection_paths(summary, models, "current"))
  expect_error(select_projection_paths(rbind(summary, summary), models, "current"))
})

test_that("scenario thresholds, richness and raster reduction agree", {
  r <- terra::rast(ncols = 3, nrows = 1, vals = c(0, 1, NA))
  f <- replicate(4, tempfile(fileext = ".tif"))
  on.exit(unlink(f))
  for (i in 1:3) terra::writeRaster(if (i == 2) 1 - r else r, f[i])
  scenarios <- make_landuse_scenarios(f[1], 1, c(2, 3), c("a", "b"))
  expect_equal(terra::values(terra::as.list(scenarios)[[1]], mat = FALSE)[2], 2)
  expect_equal(length(terra::as.list(load_scenario_collection(f[1:2]))), 2)
  expect_true(terra::is.factor(load_one_scenario(f[1], categorical = 1)))
  stack <- terra::rast(f[1:3])
  names(stack) <- c("a", "b", "c")
  th <- data.frame(species = names(stack), Thres_95 = 0.5)
  binary <- threshold_suitability(stack, th)
  expect_error(threshold_suitability(stack, th[-1, ]), "Missing threshold")
  expected <- calc_richness(binary)
  expect_equal(as.numeric(terra::values(expected)), c(1, 2, NA))
  groups <- terra::sprc(list(a = binary, b = binary))
  expect_equal(names(calc_richness_scenarios(groups, c("a", "b"))),
               c("Richness_a", "Richness_b"))
  out <- sum_binary_files_tree(f[1:3], stack, f[4], "richness", chunk_size = 2)
  expect_equal(as.numeric(terra::values(out)), as.numeric(terra::values(expected)))
})

test_that("terminal exclusions apply across scenarios, unresolved errors do not", {
  audit <- data.frame(species = c("A", "A", "B", "C"),
                      scenario = c("current", "marsh", "marsh", "current"),
                      status = c("model_failed", "skipped_current_projection_failed",
                                 "prediction_error", "non_finite_threshold"))
  excluded <- projection_exclusions(audit)
  expect_equal(excluded$species, c("A", "C"))
  expect_equal(excluded$scenario, c("current;marsh", "current"))
  expect_error(projection_exclusions(audit, "unknown"), "Unknown")
  models <- data.frame(species = c("A", "B", "C"), model_ok = TRUE)
  summary <- data.frame(species = c("A", "B", "C"), scenario = "marsh",
                        binary_path = c("a.tif", "b.tif", "c.tif"))
  expect_equal(select_projection_paths(summary, models, "marsh", excluded, FALSE),
               c(B = "b.tif"))
  markers <- make_projection_audit(list(data.frame(species = "A"),
                                        data.frame(species = "B")), models,
                                   scenario_summary = summary, scenarios = "marsh")
  expect_setequal(markers$species, c("A", "B"))
  expect_equal(sum(markers$projected), 2)
})
