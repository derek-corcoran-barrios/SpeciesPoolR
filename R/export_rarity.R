#' Export Rarity to Cloud-Optimized GeoTIFF
#'
#' This function takes a data.table of rarity results and a path to a raster template.
#' It generates a `SpatRaster` object using the `terra` package, populates it with the rarity values,
#' and writes the result out as a Cloud-Optimized GeoTIFF.
#'
#' @param Results Data frame with one `Landuse`, unique `cell` numbers and
#'   a numeric `Irr` column. Supply only cells within the grid.
#' @param path Path to a single-layer raster template.
#' @return The output path under `Results/Rarity`. Existing files are overwritten.
#' @export
export_rarity <- function(Results, path) {
  .export_metric(Results, path, "Irr", "Rarity")
}
