# Cell identifiers exceed the range of R integers but fit exactly in doubles.
Richness_PD <- read.csv("data-raw/Richness_PD.csv", colClasses = c(cell = "numeric"))
stopifnot(!anyDuplicated(Richness_PD$cell), all(Richness_PD$cell < 2^53))
save(Richness_PD, file = "data/Richness_PD.rda", compress = "xz", version = 2)
