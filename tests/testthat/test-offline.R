test_that("GBIF requests use region filters and match counts by species key", {
  local_mocked_bindings(.gbif_count = function(...) {
    args <- list(...)
    expect_identical(args$facet, "speciesKey")
    expect_null(args$speciesKey)
    data.frame(speciesKey = c(1, 1, 3), count = c(5, 1, 4))
  })
  x <- data.frame(species = c("A a", "A b"), genus = "A", family = "F", gbif_speciesKey = 1:2)
  expect_equal(count_presences(x, country = "DK", verbose = FALSE)$N, c(6, 0))
  shp <- system.file("ex/Aarhus.shp", package = "SpeciesPoolR")
  expect_match(wkt_rect_ccw(shp), "^POLYGON")
  expect_error(count_presences(x, shapefile = shp, facet_limit = 3, verbose = FALSE), "truncated")
  expect_error(count_presences(x), "exclusively")
  expect_error(count_presences_simple(x[, 1:3], country = "DK"), "gbif_speciesKey")
  expect_warning(out <- count_presences_simple(transform(x, gbif_speciesKey = NA),
                                               country = "DK"), "zero")
  expect_equal(out$N, c(0, 0))
  local_mocked_bindings(count_presences_auth = function(...) "auth")
  expect_equal(count_presences(x, country = "DK", method = "AUTH"), "auth")
})

test_that("offline taxonomy resolves synonyms and keeps the best match", {
  local_mocked_bindings(
    .verify_taxa = function(x, ...) {
      data.frame(submittedName = x, fuzzyLessScore = 1,
                 currentCanonicalFull = c("A a", "A a", "A b"))
    },
    .match_taxa = function(x) {
      data.frame(verbatim_name = x, canonicalName = x, species = x,
                 speciesKey = c(1, NA), usageKey = 1:2, rank = "SPECIES", confidence = 99)
    }
  )
  out <- Clean_Taxa(c("A a", "A aa", "A b"), verbose = FALSE)
  expect_equal(out$gbif_speciesKey, 1:2)
  expect_equal(out$Taxa, c("A a", "A b"))
})

test_that("occurrence records retain coordinates and the requested species", {
  local_mocked_bindings(.gbif_data = function(scientificName, ...) {
    list(data = data.frame(scientificName, decimalLatitude = 55, decimalLongitude = 10,
                           family = "F", genus = "A", species = scientificName))
  })
  expect_error(GetOccs(1), "character")
  expect_error(get_presences(character()), "empty")
  out <- get_presences(c("A a", "A b"), "DK")
  expect_equal(out$species, c("A a", "A b"))
  expect_equal(workflow_steps()$get_presences_with_retry("A a", country = "DK")$species, "A a")
})

test_that("land-use tables join integer cells and species", {
  path <- tempfile(fileext = ".tif")
  on.exit(unlink(path))
  r <- terra::rast(ncols = 3, nrows = 1, vals = c(1, 0, 1))
  names(r) <- "meadow"
  terra::writeRaster(r, path)
  expect_equal(generate_landuse_table(path)$cell, c(1, 3))
  lu <- generate_long_landuse_table(path)
  buffer <- data.frame(cell = 1:3, species = c("A", "A", "B"))
  lookup <- data.frame(species = c("A", "B"), Landuse = c("meadow", "Exclude"))
  expect_equal(make_final_presences(lu, buffer, lookup)$cell, 1)
  expect_equal(nrow(make_final_presences(lu, buffer[0, ], lookup)), 0)
})

test_that("failed GBIF requests and malformed responses do not yield false zeros", {
  x <- data.frame(species = "A a", genus = "A", family = "F", gbif_speciesKey = 1)
  local_mocked_bindings(.gbif_count = function(...) stop("offline"))
  expect_error(count_presences_simple(x, country = "DK", retries = 1), "offline")
  local_mocked_bindings(.gbif_count = function(...) data.frame(bad = 1))
  expect_error(count_presences_simple(x, country = "DK"), "Unexpected GBIF")
  local_mocked_bindings(.gbif_count = function(...) data.frame())
  expect_equal(count_presences_simple(x, country = "DK")$N, 0)
  local_mocked_bindings(.gbif_data = function(...) stop("offline"))
  expect_error(workflow_steps()$get_presences_with_retry("A a", retries = 1), "failed")
})

test_that("nested species key facets reach the public counts table", {
  local_mocked_bindings(.gbif_count = function(...) {
    list(list(field = "SPECIES_KEY", counts = list(list(name = "78", count = 19))))
  })
  taxa <- data.frame(species = "A a", genus = "A", family = "F", gbif_speciesKey = 78)
  expect_equal(count_presences(taxa, country = "DK", verbose = FALSE)$N, 19)
})
