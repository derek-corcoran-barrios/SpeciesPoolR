test_that("example datasets share exact, unique raster cell identifiers", {
  data("Richness_PD", package = "SpeciesPoolR")
  data("Richness_Rar", package = "SpeciesPoolR")
  ids <- Richness_PD$cell
  expect_identical(ids, Richness_Rar$cell)
  expect_identical(Richness_PD$Landuse, Richness_Rar$Landuse)
  expect_identical(anyDuplicated(ids), 0L)
  expect_identical(range(ids), c(10, 16099286673))
  expect_true(all(is.finite(ids) & ids == floor(ids)))
})
