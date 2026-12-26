# A regional demonstration using a small, equal-area European grid.
# Source this script into your session. Only live = TRUE contacts GBIF.
# The accompanying multi-group vignette explains inputs and assumptions.

.pool_gbif_rows <- function(sp, key, country, limit, output) {
  if (length(key) != 1L || is.na(key) || !grepl("^[0-9]+$", key)) {
    stop("Supply a GBIF speciesKey for ", sp)
  }
  z <- rgbif::occ_search(
    speciesKey = as.numeric(as.character(key)), country = country,
    hasCoordinate = TRUE, hasGeospatialIssue = FALSE,
    occurrenceStatus = "PRESENT", limit = limit
  )$data
  if (!is.data.frame(z) || !nrow(z)) stop("GBIF returned no records for ", sp)
  if (!all(c("speciesKey", "species") %in% names(z))) stop("Missing taxon identity.")
  z <- z[which(z$speciesKey == key & z$species == sp), , drop = FALSE]
  if (!nrow(z)) stop("Check the accepted name and GBIF key for ", sp)
  # Retain identifiers for provenance. Keep these files out of public repositories.
  keep <- intersect(c("key", "datasetKey", "license", "species", "speciesKey",
                      "eventDate", "decimalLongitude", "decimalLatitude",
                      "coordinateUncertaintyInMeters"), names(z))
  path <- file.path(output, paste0("private-gbif-", key, ".csv"))
  utils::write.csv(z[, keep], path, row.names = FALSE)
  z
}

.pool_grid <- function(predictors) {
  env <- terra::rast(predictors)
  if (!terra::same.crs(env, "EPSG:3035") || any(terra::is.factor(env)) ||
      terra::nlyr(env) < 2L || anyDuplicated(names(env)) ||
      any(names(env) %in% c("Pres", "species"))) {
    stop("Use EPSG:3035 and at least two uniquely named continuous predictors.")
  }
  values <- terra::values(env, dataframe = TRUE)
  valid <- which(rowSums(is.finite(as.matrix(values))) == ncol(values))
  if (!length(valid)) stop("No complete predictor cells.")
  # Keep entire 40 km blocks together. Withhold one of four block classes.
  xy <- terra::xyFromCell(env, valid)
  blocks <- floor(xy[, 1] / 40000) + 2 * floor(xy[, 2] / 40000)
  test <- valid[blocks %% 4 == 0]
  train <- setdiff(valid, test)
  if (length(test) < 10 || length(train) < 50) stop("Use a broader study area.")
  available <- values[train, , drop = FALSE]
  if (any(vapply(available, function(x) length(unique(x)) < 2, logical(1)))) {
    stop("Remove constant training predictors.")
  }
  list(env = env, values = values, valid = valid, test = test, train = train,
       area = prod(terra::res(env)) / 1e6,
       background = data.frame(available, Pres = 0))
}

.pool_fit <- function(raw, sp, group, grid, path, rule) {
  if (!nrow(raw)) stop("No occurrence records for ", sp)
  obs <- SpeciesPoolR::filter_valid_presences(raw)[[1]]
  points <- terra::vect(obs, geom = c("decimalLongitude", "decimalLatitude"),
                        crs = "EPSG:4326")
  xy <- terra::crds(terra::project(points, terra::crs(grid$env)))
  cell <- terra::cellFromXY(grid$env, xy)
  # Keep one record per species per complete cell.
  train <- intersect(cell, grid$train)
  test <- intersect(cell, grid$test)
  if (length(train) < 20 || length(test) < 5) {
    stop("Need at least 20 training and 5 test cells for ", sp,
         ". Inspect coverage and sampling before continuing.")
  }
  pres <- data.frame(grid$values[train, , drop = FALSE], Pres = 1)
  model <- SpeciesPoolR::ModelSpecies(rbind(pres, grid$background))
  if (is.null(model)) stop("Model failed for ", sp)
  models <- stats::setNames(list(model), sp)
  suit <- SpeciesPoolR::PredictSuitability(models, grid$env)
  score <- terra::values(suit, mat = FALSE)
  if (!all(is.finite(score[grid$valid])) || diff(range(score[grid$valid])) <= 0) {
    stop("Invalid or flat prediction for ", sp)
  }
  ref <- obs[match(train, cell), , drop = FALSE]
  cut <- SpeciesPoolR::create_thresholds(suit, ref)
  check <- SpeciesPoolR::assess_projection_status(
    suit, cut, sp, threshold = rule, complete_presence_records = length(train)
  )
  if (check$status != "projected") stop(sp, " failed checks. ", check$reason)
  bin <- SpeciesPoolR::threshold_suitability(suit, cut, threshold = rule)
  terra::writeRaster(bin, path, datatype = "INT1U")

  # Rank test presences against all test cells, with half credit for ties.
  a <- score[test]
  b <- score[grid$test]
  ranks <- rank(c(a, b))[seq_along(a)]
  auc <- (sum(ranks) - length(a) * (length(a) + 1) / 2) / (length(a) * length(b))
  data.frame(
    species = sp, group = group, records = nrow(raw),
    train_cells = length(train), test_cells = length(test),
    cutoff = cut[[rule]], test_capture = mean(a >= cut[[rule]]),
    test_area_fraction = mean(b >= cut[[rule]]), presence_background_auc = auc,
    scenario = "current", model_ok = TRUE, status = check$status,
    binary_path = path, rule = rule
  )
}

.pool_results <- function(audit, grid, output) {
  paths <- SpeciesPoolR::select_projection_paths(audit, audit, "current")
  db <- file.path(output, "pool.sqlite")
  SpeciesPoolR::build_pool_index(list(current = paths), db)
  selection <- data.frame(cell = grid$valid, scenario = "current")
  pool <- SpeciesPoolR::summarise_pool(db, selection, grid$area)
  hits <- SpeciesPoolR::query_pool(db, selection)
  # For this small example only, cross-check SQLite against all input rasters.
  direct <- terra::values(terra::rast(unname(paths)))[grid$valid, , drop = FALSE]
  index <- cbind(match(hits$cell, grid$valid), match(hits$species, names(paths)))
  stopifnot(
    all(pool$cells$cell == grid$valid),
    all(rowSums(direct) == pool$cells$richness),
    all(colSums(direct) == pool$species$cells[match(names(paths), pool$species$species)]),
    sum(direct) == nrow(hits), all(direct[index] == 1)
  )
  audit$area_km2 <- pool$species$area_km2[match(audit$species, pool$species$species)]
  audit$binary_path <- basename(audit$binary_path)
  write_table <- function(x, name) utils::write.csv(x, file.path(output, name), row.names = FALSE)
  write_table(audit, "species.csv")
  write_table(pool$thresholds, "thresholds.csv")
  write_table(pool$turnover, "turnover.csv")
  cells <- pool$cells
  cells$test <- cells$cell %in% grid$test
  for (g in unique(audit$group)) {
    cols <- match(audit$species[audit$group == g], names(paths))
    cells[[paste0("richness_", g)]] <- rowSums(direct[, cols, drop = FALSE])
  }
  write_table(cells, "cells.csv")
  r <- terra::setValues(grid$env[[1]], NA_real_)
  r[grid$valid] <- cells$richness
  names(r) <- "richness"
  terra::writeRaster(r, file.path(output, "richness.tif"))
  writeLines(capture.output(utils::sessionInfo()), file.path(output, "session.txt"))
  invisible(list(db = db, cell_area_km2 = grid$area, audit = audit, cells = cells, pool = pool))
}

run_multigroup <- function(taxa, predictors, output, records = NULL,
                           live = FALSE, country = "DK", limit = 1000L,
                           rule = c("Thres_95", "Thres_90", "Thres_99")) {
  rule <- match.arg(rule)
  if (!is.data.frame(taxa) || !all(c("species", "group") %in% names(taxa)) ||
      anyNA(taxa[c("species", "group")]) || anyDuplicated(taxa$species) ||
      any(!nzchar(trimws(taxa$species))) || any(!nzchar(trimws(taxa$group))) ||
      length(unique(taxa$group)) < 2) stop("Supply unique species in at least two groups.")
  if (is.null(records) != isTRUE(live)) stop("Supply records OR set live = TRUE.")
  required <- c("species", "decimalLongitude", "decimalLatitude")
  if (!live && (!is.data.frame(records) || !all(required %in% names(records)))) {
    stop("Supply species, decimalLongitude and decimalLatitude.")
  }
  if (file.exists(output)) stop("Choose a new output directory.")
  grid <- .pool_grid(predictors)
  if (!dir.create(output, recursive = TRUE)) stop("Could not create output directory.")
  fit_one <- function(i) {
    sp <- as.character(taxa$species[i])
    message(sprintf("[%d/%d] %s", i, nrow(taxa), sp))
    raw <- if (live) {
      .pool_gbif_rows(sp, taxa$speciesKey[i], country, limit, output)
    } else {
      records[which(records$species == sp), required, drop = FALSE]
    }
    path <- file.path(output, sprintf("species-%02d.tif", i))
    .pool_fit(raw, sp, as.character(taxa$group[i]), grid, path, rule)
  }
  # A failed fit must never become an all-zero species layer.
  audit <- do.call(rbind, lapply(seq_len(nrow(taxa)), fit_one))
  .pool_results(audit, grid, output)
}
