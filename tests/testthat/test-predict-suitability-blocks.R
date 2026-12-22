make_test_prediction_raster <- function() {
  climate <- terra::rast(
    nrows = 4,
    ncols = 5,
    xmin = 0,
    xmax = 5,
    ymin = 0,
    ymax = 4
  )
  terra::values(climate) <- seq_len(terra::ncell(climate)) / 100
  names(climate) <- "climate"

  landuse <- terra::rast(climate)
  terra::values(landuse) <- rep(c(1L, 2L), length.out = terra::ncell(landuse))
  levels(landuse) <- data.frame(
    ID = c(1L, 2L),
    Landuse = c("forest", "open")
  )
  names(landuse) <- "Landuse"

  c(climate, landuse)
}

make_test_maxnet <- function() {
  set.seed(20260819)

  training <- data.frame(
    climate = seq(0.001, 1, length.out = 400),
    Landuse = factor(
      rep(c("forest", "open"), length.out = 400),
      levels = c("forest", "open")
    )
  )

  probability <- stats::plogis(
    -1 +
      2 * training$climate +
      0.6 * (training$Landuse == "forest")
  )
  presence <- stats::rbinom(nrow(training), size = 1L, prob = probability)

  maxnet::maxnet(
    p = presence,
    data = training,
    f = maxnet::maxnet.formula(
      p = presence,
      data = training,
      classes = "l"
    ),
    addsamplestobackground = FALSE
  )
}

test_that("block prediction is file-backed and preserves factor labels", {
  env <- make_test_prediction_raster()
  model <- make_test_maxnet()

  output_file <- tempfile(fileext = ".tif")
  on.exit(unlink(output_file), add = TRUE)

  result <- SpeciesPoolR:::predict_maxnet_raster(
    Env = env,
    Mod = model,
    filename = output_file,
    blocks_in_memory = 4L
  )

  input <- terra::as.data.frame(env)
  expected <- as.numeric(
    stats::predict(
      model,
      newdata = input,
      type = "cloglog"
    )
  )

  expect_s4_class(result, "SpatRaster")
  expect_true(nzchar(terra::sources(result)[1]))
  expect_equal(
    terra::values(result, mat = FALSE),
    expected,
    tolerance = 1e-6
  )
})

test_that("block prediction preserves cells with incomplete predictors as NA", {
  env <- make_test_prediction_raster()
  climate_values <- terra::values(env[["climate"]], mat = FALSE)
  climate_values[3] <- NA_real_
  terra::values(env[["climate"]]) <- climate_values

  result <- SpeciesPoolR:::predict_maxnet_raster(
    Env = env,
    Mod = make_test_maxnet(),
    blocks_in_memory = 4L
  )

  expect_true(is.na(terra::values(result, mat = FALSE)[3]))
})

test_that("NULL models receive a file-backed zero raster", {
  result <- PredictSuitability(
    Models = list("Test species" = NULL),
    file = make_test_prediction_raster(),
    categorical = "Landuse",
    blocks_in_memory = 4L
  )

  expect_identical(names(result), "Test species")
  expect_true(nzchar(terra::sources(result)[1]))
  expect_true(all(terra::values(result, mat = FALSE) == 0))
})

test_that("a fitted species yields audited indexable predictions", {
  root <- tempfile()
  dir.create(root)
  on.exit(unlink(root, recursive = TRUE))
  file <- file.path(root, "environment.tif")
  env <- make_test_prediction_raster()
  terra::writeRaster(env, file)
  records <- data.frame(species = "plant", decimalLongitude = rep(0.5:3.5, 2),
                        decimalLatitude = rep(c(1.5, 2.5), each = 4))
  boundary <- terra::as.polygons(terra::ext(env), crs = terra::crs(env))
  steps <- workflow_steps()
  project <- function(models, root, minimum = 7) {
    steps$project_current_species(models, records, boundary, file, "Landuse",
                                  root, minimum_complete_presences = minimum)
  }
  failed <- project(list(plant = NULL), file.path(root, "failed"))
  expect_equal(read_projection_status(failed)$status, "model_failed")
  expect_equal(nrow(steps$read_projection_summaries(list(failed))), 0)
  models <- list(plant = make_test_maxnet())
  products <- project(models, root)
  status <- read_projection_status(products["status"])
  expect_equal(status$status, "projected", info = status$reason)
  expect_true(all(file.exists(products)))
  summary <- steps$read_projection_summaries(list(products))
  paths <- select_projection_paths(summary, summarise_model_branches(list(models)), "current")
  db <- file.path(root, "index.sqlite")
  build_pool_index(list(current = paths), db)
  plan <- data.frame(cell = seq_len(terra::ncell(env)), scenario = "current")
  expect_equal(nrow(query_pool(db, plan)), summary$predicted_cells_Thres_95)
  excluded <- project(models, file.path(root, "excluded"), 9)
  expect_equal(read_projection_status(excluded)$status, "insufficient_complete_presences")
})
