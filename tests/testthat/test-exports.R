test_that("presence files round-trip multiple species and scenarios", {
  root <- tempfile()
  on.exit(unlink(root, recursive = TRUE))
  x <- data.frame(species = c("A a", "B b", "A a"), cell = 1:3,
                  Landuse = c("meadow", "meadow", "bog"))
  expect_length(export_final_presences(x, root), 3)
  expect_equal(GetLandusePresences(root, "bog")$cell, 3L)
  expect_setequal(GetLandusePresences(root, "meadow")$species, c("A a", "B b"))
  expect_equal(nrow(GetLandusePresences(root, "forest")), 0)
  expect_error(export_final_presences(transform(x, Landuse = ".."), root), "Invalid")
})

test_that("metric exports are cloud-optimized rasters with the expected cells", {
  root <- tempfile()
  dir.create(root)
  previous <- setwd(root)
  on.exit({
    setwd(previous)
    unlink(root, recursive = TRUE)
  })
  r <- terra::rast(nrows = 1, ncols = 3, vals = c(1, 1, NA))
  terra::writeRaster(r, "grid.tif")
  x <- data.frame(cell = 2L, Landuse = "meadow", SR = 5, PD = 2, Irr = 0.5)
  files <- c(export_richness(x, "grid.tif"), export_pd(x, "grid.tif"),
             export_rarity(x, "grid.tif"))
  for (i in seq_along(files)) {
    expect_true(any(grepl("LAYOUT=COG", terra::describe(files[i]))))
    expect_equal(as.numeric(terra::values(terra::rast(files[i]))),
                 c(0, c(5, 2, 0.5)[i], NA))
  }
  expect_error(export_richness(rbind(x, x), "grid.tif"), "unique")
})
