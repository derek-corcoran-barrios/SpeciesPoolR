test_that("a generated targets pipeline reaches its audit without remote services", {
  root <- tempfile()
  dir.create(root)
  on.exit(unlink(root, recursive = TRUE), add = TRUE)
  taxa <- data.frame(species = c("A alba", "B beta", "C cera"),
                     genus = LETTERS[1:3], family = "Example", kingdom = "Plantae",
                     class = "Magnoliopsida", gbif_speciesKey = 1:3)
  csv <- file.path(root, "taxa.csv")
  utils::write.csv(taxa, csv, row.names = FALSE)
  env <- terra::rast(nrows = 20, ncols = 20, xmin = 9, xmax = 12,
                     ymin = 54, ymax = 57, vals = seq_len(400) / 400)
  names(env) <- "climate"
  f <- file.path(root, "climate.tif")
  terra::writeRaster(env, f)
  local_mocked_bindings(
    .gbif_count = function(...) data.frame(speciesKey = 1:3, count = 20),
    .gbif_data = function(scientificName, ...) {
      list(data = data.frame(species = scientificName, scientificName = scientificName,
                 family = "Example", genus = substr(scientificName, 1, 1),
                 decimalLongitude = rep(seq(9.3, 11.4, length.out = 5), 4),
                 decimalLatitude = rep(c(54.5, 55, 55.5, 56), each = 5)))
    },
    build_rtrees_tree = function(...) {
      ape::read.tree(text = "((A_alba:1,B_beta:1):1,C_cera:2);")
    }
  )
  result <- run_workflow(csv, f, country = "DK", categorical = NULL, groups = "plant",
                         script = file.path(root, "pipeline.R"), store = file.path(root, "store"),
                         output_dir = root, run = FALSE, retries = 1, error = "stop",
                         dist = 50000, workers = 1)
  # Run in this process so mocks are inherited, with no background workers.
  targets::tar_make(script = result$script, store = result$store, use_crew = FALSE,
                    callr_function = NULL, reporter = "silent", envir = new.env())
  audit <- targets::tar_read_raw("Workflow_audit", store = result$store)
  expect_equal(audit$projected_species, 3)
  expect_true(audit$complete_tree_coverage)
  expect_equal(audit$pd_groups, 1)
  expect_lt(abs(audit$range_rarity_difference), 1e-4)
})
