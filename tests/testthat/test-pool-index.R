pool_file <- function(x, nc = 3, xmin = 0) {
  r <- terra::rast(ncols = nc, nrows = length(x) / nc, xmin = xmin,
                   xmax = xmin + nc, ymin = 0, ymax = length(x) / nc, vals = x)
  f <- tempfile(fileext = ".tif")
  terra::writeRaster(r, f)
  f
}

test_that("mixed pathways use species names, unique rook edges and all taxa", {
  a <- pool_file(c(1, 1, 0, 0, 0, NA))
  b <- pool_file(c(0, 1, 1, 0, 0, 0))
  z <- pool_file(rep(0, 6))
  db <- tempfile()
  on.exit(unlink(c(db, a, b, z)))
  build_pool_index(list(forest = c(A = a, B = b, C = z),
                        bog = c(C = z, B = a, A = b)), db, block_rows = 1)
  plan <- data.frame(cell = 1:5, scenario = c("forest", "bog", "bog", "bog", "forest"))
  hits <- query_pool(db, plan)
  expect_equal(hits$species, c("A", "A", "B", "A"))
  expect_equal(hits$cell, c(1, 2, 2, 3))
  out <- summarise_pool(db, plan, 0.04, c(0, 0.04, 0.12))
  expect_equal(out$cells$richness, c(1, 2, 1, 0, 0))
  expect_equal(out$species$cells, c(3, 1, 0))
  expect_equal(out$species$area_km2, c(0.12, 0.04, 0))
  expect_equal(out$thresholds$proportion, c(2/3, 1/3, 0))
  expect_equal(out$turnover, data.frame(pairs = 4, empty_pairs = 1,
                                        sorensen = 2/3, jaccard = 0.75))
  isolated <- summarise_pool(db, plan[3:4, ], 1)
  expect_equal(isolated$turnover$pairs, 0)
  expect_true(is.na(isolated$turnover$sorensen))
  expect_equal(nrow(query_pool(db, plan[4:5, ])), 0)
  expect_error(query_pool(db, data.frame(cell = 6, scenario = "bog")), "Incomplete")
  expect_error(query_pool(db, plan[c(1, 1), ]), "unique")
  expect_error(query_pool(db, transform(plan, cell = cell + 0.1)), "unique")
  expect_error(query_pool(db, transform(plan, scenario = "other")), "Unknown")
  expect_error(query_pool(db, plan[0, ]), "non-empty")
  expect_error(summarise_pool(db, plan, -1), "positive")
  expect_error(summarise_pool(db, plan, 1, NA_real_), "threshold")
  expect_error(build_pool_index(list(x = c(A = a)), db), "exists")
})

test_that("invalid rasters cannot leave a partial database", {
  db <- tempfile()
  a <- pool_file(rep(1, 6))
  b <- pool_file(rep(1, 6), xmin = 0.01)
  bad <- pool_file(c(0, 0, 2))
  on.exit(unlink(c(db, a, b, bad)))
  expect_error(build_pool_index(list(c(A = a)), db), "scenario")
  expect_error(build_pool_index(list(x = c(A = a), y = c(B = a)), db), "species")
  expect_error(build_pool_index(list(x = c(A = a)), db, 0), "block_rows")
  expect_error(build_pool_index(list(x = c(A = a, B = b)), db), "aligned")
  expect_error(build_pool_index(list(x = c(A = bad)), db), "binary")
  expect_false(file.exists(db))
})
