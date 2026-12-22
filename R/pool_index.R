#' Index and evaluate species pools across scenarios
#'
#' Build a reusable SQLite database from aligned binary raster files.
#' Query the predicted presences for one allocation, or summarise it without
#' transferring the full assemblage table to R. Use a common species set
#' across scenarios (see [select_projection_paths()]).
#'
#' @param paths Named list of scenarios, each a named character vector of
#'   single-layer raster paths. Vector names are species. Values must be
#'   zero or one. Any missing prediction invalidates that scenario and cell.
#' @param db Path to a SQLite file. Building requires a new file.
#' @param block_rows Maximum raster rows read at once.
#' @param selection Data frame with integer-valued `cell` (one-based terra
#'   cell numbers) and `scenario` (scenario names), one row per selected cell.
#' @param cell_area_km2 Positive area of one cell in square kilometres.
#'   Use only for equal-area cells. No units are inferred from coordinates.
#' @param thresholds_km2 Finite non-negative areas. Comparisons are strict.
#' @return `build_pool_index()` returns the database path invisibly.
#'   `query_pool()` returns a data frame of cell, scenario and species for
#'   presences only. `summarise_pool()` returns a list with `cells` (including
#'   zero richness), `species` (including zero area), `thresholds` (fraction
#'   of all indexed species exceeding each area), and `turnover` (median
#'   pairwise dissimilarities across unique orthogonal neighbours, excluding
#'   pairs of two empty cells). With no informative pairs, medians are NA.
#' @examples
#' r <- terra::rast(nrows = 1, ncols = 3, vals = c(1, 1, 0))
#' f <- tempfile(fileext = ".tif")
#' terra::writeRaster(r, f)
#' db <- tempfile(fileext = ".sqlite")
#' build_pool_index(list(meadow = c(clover = f)), db)
#' plan <- data.frame(cell = 1:3, scenario = "meadow")
#' query_pool(db, plan)
#' summarise_pool(db, plan, cell_area_km2 = 0.04, thresholds_km2 = 0.05)
#' unlink(c(db, f))
#' @export
build_pool_index <- function(paths, db, block_rows = 256L) {
  named <- function(x) {
    length(x) > 0 && !is.null(names(x)) && !anyNA(names(x)) &&
      all(nzchar(trimws(names(x)))) && !anyDuplicated(names(x))
  }
  if (!is.list(paths) || !named(paths)) stop("Supply unique scenario names.")
  species <- names(paths[[1L]])
  for (x in paths) {
    if (!is.character(x) || !named(x) || !setequal(names(x), species)) {
      stop("Supply the same unique species names in every scenario.")
    }
  }
  if (!is.numeric(block_rows) || length(block_rows) != 1L ||
      !is.finite(block_rows) || block_rows < 1 || block_rows != floor(block_rows)) {
    stop("Use a positive integer for block_rows.")
  }
  .assert_scalar_character(db, "db")
  if (file.exists(db)) stop("Database already exists.")
  grid <- terra::rast(paths[[1L]][[1L]])
  tmp <- tempfile(tmpdir = dirname(db), fileext = ".sqlite")
  on.exit(unlink(tmp), add = TRUE)
  .write_pool_index(tmp, paths, grid, species, block_rows)
  if (file.exists(db) || !file.rename(tmp, db)) stop("Could not publish database.")
  invisible(db)
}

.write_pool_index <- function(tmp, paths, grid, species, block_rows) {
  con <- DBI::dbConnect(RSQLite::SQLite(), tmp)
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  DBI::dbWithTransaction(con, {
    DBI::dbWriteTable(con, "grid", data.frame(nr = nrow(grid), nc = ncol(grid),
      crs = terra::crs(grid), xmin = terra::xmin(grid), xmax = terra::xmax(grid),
      ymin = terra::ymin(grid), ymax = terra::ymax(grid)))
    DBI::dbWriteTable(con, "scenarios", data.frame(sid = seq_along(paths),
      scenario = names(paths)))
    DBI::dbWriteTable(con, "taxa", data.frame(id = seq_along(species), species))
    DBI::dbExecute(con, "CREATE TABLE presence (sid INTEGER, cell INTEGER, id INTEGER)")
    DBI::dbExecute(con, "CREATE TABLE missing (sid INTEGER, cell INTEGER,
      PRIMARY KEY(sid, cell)) WITHOUT ROWID")
    for (s in seq_along(paths)) {
      for (i in seq_along(species)) {
        r <- terra::rast(paths[[s]][[species[i]]])
        if (terra::nlyr(r) != 1 ||
            !identical(as.vector(terra::ext(grid)), as.vector(terra::ext(r))) ||
            !terra::compareGeom(grid, r, stopOnError = FALSE,
                                tolerance = 0)) {
          stop("Expected aligned single-layer rasters for ", species[i])
        }
        .index_raster(con, r, s, i, block_rows)
      }
    }
    DBI::dbExecute(con, "CREATE UNIQUE INDEX by_cell ON presence(sid, cell, id)")
  })
}

.index_raster <- function(con, r, s, i, block_rows) {
  terra::readStart(r)
  on.exit(terra::readStop(r), add = TRUE)
  for (row in seq(1, nrow(r), by = block_rows)) {
    v <- terra::readValues(r, row = row, nrows = min(block_rows, nrow(r) - row + 1))
    if (any(v != 0 & v != 1, na.rm = TRUE)) stop("Expected binary raster values.")
    offset <- (row - 1) * ncol(r)
    unknown <- which(is.na(v))
    if (length(unknown)) {
      DBI::dbExecute(con, "INSERT OR IGNORE INTO missing VALUES (?, ?)",
                     params = list(rep(s, length(unknown)), offset + unknown))
    }
    hits <- which(v == 1)
    if (length(hits)) {
      DBI::dbAppendTable(con, "presence", data.frame(sid = s, cell = offset + hits, id = i))
    }
  }
}

.pool_selection <- function(con, selection) {
  grid <- DBI::dbGetQuery(con, "SELECT nr, nc FROM grid")
  scenarios <- DBI::dbReadTable(con, "scenarios")
  if (!is.data.frame(selection) || !all(c("cell", "scenario") %in% names(selection)) ||
      !nrow(selection)) stop("Supply a non-empty cell and scenario table.")
  cell <- selection[["cell"]]
  if (!is.numeric(cell) || any(!is.finite(cell)) || any(cell != floor(cell)) ||
      any(cell < 1 | cell > as.double(grid$nr) * grid$nc) || anyDuplicated(cell)) {
    stop("Each cell must be a unique integer within the grid.")
  }
  sid <- scenarios$sid[match(as.character(selection[["scenario"]]), scenarios$scenario)]
  if (anyNA(sid)) stop("Unknown scenario.")
  DBI::dbExecute(con, "CREATE TEMP TABLE chosen (cell INTEGER PRIMARY KEY, sid INTEGER)")
  DBI::dbExecute(con, "INSERT INTO chosen VALUES (?, ?)", params = list(cell, sid))
  bad <- DBI::dbGetQuery(con, "SELECT c.cell FROM chosen c CROSS JOIN missing m
    ON m.sid = c.sid AND m.cell = c.cell LIMIT 1")
  if (nrow(bad)) stop("Incomplete predictions for cell ", bad$cell)
  grid$nc
}

#' @rdname build_pool_index
#' @export
query_pool <- function(db, selection) {
  con <- DBI::dbConnect(RSQLite::SQLite(), db, flags = RSQLite::SQLITE_RO)
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  .pool_selection(con, selection)
  DBI::dbGetQuery(con, "SELECT c.cell, s.scenario, t.species
    FROM chosen c CROSS JOIN presence p ON c.sid = p.sid AND c.cell = p.cell
    JOIN scenarios s ON s.sid = c.sid JOIN taxa t ON t.id = p.id
    ORDER BY c.cell, t.id")
}

#' @rdname build_pool_index
#' @export
summarise_pool <- function(db, selection, cell_area_km2, thresholds_km2 = c(10, 500)) {
  if (!is.numeric(cell_area_km2) || length(cell_area_km2) != 1 ||
      !is.finite(cell_area_km2) || cell_area_km2 <= 0) stop("Supply positive cell area.")
  if (!is.numeric(thresholds_km2) || !length(thresholds_km2) ||
      any(!is.finite(thresholds_km2) | thresholds_km2 < 0)) stop("Invalid thresholds.")
  con <- DBI::dbConnect(RSQLite::SQLite(), db, flags = RSQLite::SQLITE_RO)
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  nc <- .pool_selection(con, selection)
  cells <- DBI::dbGetQuery(con, "SELECT c.cell, s.scenario, count(p.id) AS richness
    FROM chosen c JOIN scenarios s ON c.sid = s.sid
    LEFT JOIN presence p ON p.sid = c.sid AND p.cell = c.cell
    GROUP BY c.cell ORDER BY c.cell")
  species <- DBI::dbGetQuery(con, "WITH counts AS (
    SELECT p.id, count(*) AS n FROM chosen c CROSS JOIN presence p
    ON p.sid = c.sid AND p.cell = c.cell GROUP BY p.id)
    SELECT species, coalesce(n, 0) AS cells FROM taxa LEFT JOIN counts USING(id)
    ORDER BY taxa.id")
  species$area_km2 <- species$cells * cell_area_km2
  thresholds <- data.frame(threshold_km2 = thresholds_km2,
    proportion = vapply(thresholds_km2, function(x) mean(species$area_km2 > x), numeric(1)))
  list(cells = cells, species = species, thresholds = thresholds,
       turnover = .pool_turnover(con, cells, nc))
}

.pool_turnover <- function(con, cells, nc) {
  # Only east and south. Never join the end of one row to the next.
  pairs <- DBI::dbGetQuery(con, "WITH edges AS (
    SELECT a.cell AS u, b.cell AS v, a.sid AS s, b.sid AS t FROM chosen a
    JOIN chosen b ON b.cell = a.cell + 1 WHERE a.cell % :nc != 0
    UNION ALL
    SELECT a.cell, b.cell, a.sid, b.sid FROM chosen a
    JOIN chosen b ON b.cell = a.cell + :nc)
    SELECT u, v, (SELECT count(*) FROM presence p JOIN presence q ON q.id = p.id
      WHERE p.sid = e.s AND p.cell = e.u AND q.sid = e.t AND q.cell = e.v) AS shared
    FROM edges e", params = list(nc = nc))
  richness <- function(x) cells$richness[match(x, cells$cell)]
  total <- richness(pairs$u) + richness(pairs$v)
  use <- total > 0
  total <- total[use]
  shared <- pairs$shared[use]
  data.frame(pairs = length(total), empty_pairs = sum(!use),
             sorensen = 1 - stats::median(2 * shared / total),
             jaccard = 1 - stats::median(shared / (total - shared)))
}
