#' Export Phylogenetic Diversity to Cloud-Optimized GeoTIFF
#'
#' This function takes a data.table of Phylogenetic Diversity results and a path to a raster template.
#' It generates a `SpatRaster` object using the `terra` package, populates it with the Phylogenetic Diversity values,
#' and writes the result out as a Cloud-Optimized GeoTIFF.
#'
#' @param Results Data frame with one `Landuse`, unique `cell` numbers and
#'   a numeric `PD` column. Supply only cells within the grid.
#' @param path Path to a single-layer raster template.
#' @return The output path under `Results/PD`. Existing files are overwritten.
#' @export
#' @examples
#' if (interactive()) {
#'   # Writes under Results in the current directory.
#'   f <- system.file("ex/LU.tif", package = "SpeciesPoolR")
#'   export_pd(data.frame(cell = 1, Landuse = "meadow", PD = 1), f)
#' }
export_pd <- function(Results, path) {
  .export_metric(Results, path, "PD", "PD")
}
