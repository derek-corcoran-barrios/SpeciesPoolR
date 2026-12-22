#' Write Cloud-Optimized GeoTIFF (COG)
#'
#' Writes a `SpatRaster` using GDAL's Cloud Optimized GeoTIFF driver.
#'
#' @param SpatRaster A `SpatRaster` to write out.
#' @param Name Output file path, including the `.tif` extension.
#'
#' @return Invisibly, a file-backed `SpatRaster`.
#'
#' @importFrom terra writeRaster
#'
#' @export
#' @examples
#' r <- terra::rast(nrows = 2, ncols = 2, vals = c(1, 0, 1, 1))
#' names(r) <- "A"
#' f <- tempfile(fileext = ".tif")
#' write_cog(r, f)
#' unlink(f)
write_cog <- function(SpatRaster, Name) {
  terra::writeRaster(
    x = SpatRaster,
    filename = Name, overwrite = TRUE,
    filetype = "COG", gdal = "COMPRESS=DEFLATE"
  )
}

.export_metric <- function(results, path, column, metric) {
  landuse <- unique(as.character(results$Landuse))
  if (length(landuse) != 1L || is.na(landuse) || !nzchar(landuse) ||
      grepl("[/\\\\]", landuse)) {
    stop("Supply one land-use name without path separators.")
  }
  if (!all(c("cell", column) %in% names(results))) {
    stop("Missing cell or metric column.")
  }
  template <- terra::rast(path)
  if (terra::nlyr(template) != 1L) stop("Supply a single-layer template.")
  cells <- as.numeric(as.character(results$cell))
  if (any(!is.finite(cells) | cells < 1 | cells > terra::ncell(template) |
          cells != floor(cells)) || anyDuplicated(cells)) {
    stop("Supply unique, valid cell numbers.")
  }
  out <- terra::ifel(is.na(template), NA, 0)
  out[cells] <- results[[column]]
  names(out) <- paste(metric, landuse, sep = "_")
  folder <- file.path("Results", metric)
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  file <- file.path(folder, paste0(names(out), ".tif"))
  write_cog(out, file)
  file
}
