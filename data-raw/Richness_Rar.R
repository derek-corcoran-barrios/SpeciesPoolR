# The original export wrote integer64 cell IDs as their underlying doubles.
# Verify every bit pattern and land-use label before restoring numeric IDs.
Richness_Rar <- read.csv("data-raw/Richness_Rar.csv")
reference <- read.csv("data-raw/Richness_PD.csv", colClasses = c(cell = "numeric"))
stopifnot(
  identical(Richness_Rar$cell, unclass(bit64::as.integer64(reference$cell))),
  identical(Richness_Rar$Landuse, reference$Landuse),
  !anyDuplicated(reference$cell)
)
Richness_Rar$cell <- reference$cell
save(Richness_Rar, file = "data/Richness_Rar.rda", compress = "xz", version = 2)
