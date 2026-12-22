#' Export Final Species Presences to CSV Files
#'
#' This function exports the final filtered species presences to CSV files. The data is grouped by land-use type, and each species is saved in a separate CSV file within a folder corresponding to its land-use type.
#'
#' @param DF A data frame containing the final species presences with columns including `species` and `Landuse`.
#' @param folder A string specifying the directory where the CSV files should be saved. The function will create subfolders for each land-use type within this directory.
#'
#' @return The paths of the headerless CSV files, invisibly. Records are
#'   appended to existing files for compatibility with batched workflows.
#' @export
#' @examples
#' records <- data.frame(cell = c(1, 1, 2, 2), species = c("A", "B", "A", "C"),
#'                       Landuse = "meadow")
#' folder <- tempfile()
#' export_final_presences(records, folder)
#' GetLandusePresences(folder, "meadow")
#' unlink(folder, recursive = TRUE)
export_final_presences <- function(DF, folder) {
  required <- c("cell", "species", "Landuse")
  if (!all(required %in% names(DF))) stop("Supply cell, species and Landuse.")
  df <- as.data.frame(DF)[required]
  if (anyNA(df) || any(!nzchar(df$species)) || any(!nzchar(df$Landuse)) ||
      any(df$Landuse %in% c(".", "..")) || any(grepl("[/\\\\]", df$Landuse))) {
    stop("Invalid presence records or land-use names.")
  }
  paths <- character()
  for (lu in unique(as.character(df$Landuse))) {
    directory <- file.path(folder, lu)
    dir.create(directory, showWarnings = FALSE, recursive = TRUE)
    rows <- df[df$Landuse == lu, , drop = FALSE]
    groups <- split(rows, as.character(rows$species))
    files <- file.path(directory, paste0(janitor::make_clean_names(names(groups)), ".csv"))
    for (i in seq_along(groups)) {
      readr::write_csv(groups[[i]], files[i], append = TRUE, col_names = FALSE)
    }
    paths <- c(paths, files)
  }
  invisible(paths)
}
