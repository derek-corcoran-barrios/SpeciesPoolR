# Fit and map a simple species distribution model

Where might a moisture-loving plant find suitable habitat? In this
example you will fit one presence-background model, map its predictions,
and see how a cutoff changes the number of cells classified as suitable.
Everything runs offline with simulated data. You only need SpeciesPoolR
and its required dependencies.

``` r

library(SpeciesPoolR)
library(terra)
set.seed(42)
```

## Create a landscape and occurrence records

Imagine a 40 by 40 grid where temperature increases towards the east and
moisture towards the north. Each cell has a mean temperature in degrees
Celsius and a moisture index between zero and one.

``` r

env <- rast(nrows = 40, ncols = 40, nlyrs = 2,
            xmin = 9, xmax = 10, ymin = 55, ymax = 56,
            crs = "EPSG:4326")
xy <- xyFromCell(env, seq_len(ncell(env)))
temperature <- 8 + 8 * (xy[, 1] - 9)
moisture <- xy[, 2] - 55
values(env) <- cbind(temperature, moisture)
names(env) <- c("temperature", "moisture")
```

We simulate 80 records for a fictional plant that favours temperatures
around 12 degrees and relatively moist sites. The weights below control
where we sample records. The model will only see the resulting locations
and the two predictors.

``` r

weights <- dnorm(temperature, 12, 1.3) * dnorm(moisture, 0.7, 0.18)
cells <- sample.int(ncell(env), 80, prob = weights)
obs <- data.frame(
  species = "Example plant",
  decimalLongitude = xy[cells, 1],
  decimalLatitude = xy[cells, 2]
)
head(obs, 3)
```

    ##         species decimalLongitude decimalLatitude
    ## 1 Example plant           9.7625         55.9375
    ## 2 Example plant           9.5875         55.3125
    ## 3 Example plant           9.5375         55.8375

## Fit one model

[`FitSpeciesModels()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/FitSpeciesModels.md)
extracts the environmental values at the records and samples background
cells from the raster cropped to the extent of an expanded hull around
the records. Background cells describe available conditions and may
include occupied sites. The function fits a maximum entropy model with
`maxnet` and returns a named list, even for one species.

``` r

predictors <- tempfile(fileext = ".tif")
writeRaster(env, predictors)
models <- FitSpeciesModels(obs, file = predictors)
stopifnot(inherits(models[["Example plant"]], "maxnet"))
names(models)
```

    ## [1] "Example plant"

The check stops the example if fitting fails. Check for missing
predictor values and a lack of variation if you get a `NULL` model with
your own data.

## Map suitability

[`PredictSuitability()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/PredictSuitability.md)
projects the fitted model across the grid using the complementary
log-log scale. Higher values indicate more suitable conditions under the
fitted model. Estimating occupancy probability would require additional
assumptions about sampling and detection.

``` r

suitability <- PredictSuitability(models, file = predictors)
scores <- values(suitability, mat = FALSE)
range(scores, na.rm = TRUE)
```

    ## [1] 0.002406975 0.902972758

``` r

stopifnot(any(is.finite(scores)), diff(range(scores, na.rm = TRUE)) > 0)
```

For this simulated landscape we expect a gradient. A flat zero map can
also result from a failed projection. Inspect prediction messages before
interpreting such a map as an absence of suitable habitat.

## Choose a cutoff and compare maps

[`create_thresholds()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/create_thresholds.md)
extracts the scores at the occurrence locations. `Thres_95` is their
fifth percentile. Cells scoring at or above that value receive a 1. The
95 refers to the approximate share of calibration records retained. It
says nothing about model accuracy on new observations.

``` r

cutoffs <- create_thresholds(suitability, obs)
cutoffs
```

    ##         species Thres_99  Thres_95  Thres_90
    ## 1 Example plant 0.141989 0.1915545 0.3120397

``` r

suitable <- threshold_suitability(suitability, cutoffs, threshold = "Thres_95")
```

``` r

draw_maps <- function() {
  old <- par(mfrow = c(1, 2), mar = c(2, 2, 3, 2))
  on.exit(par(old))
  plot(suitability, main = "Suitability", col = hcl.colors(60, "YlGnBu", rev = TRUE))
  points(obs$decimalLongitude, obs$decimalLatitude, pch = 21, bg = "white", cex = 0.6)
  plot(suitable, main = "Suitable cells", breaks = c(-0.5, 0.5, 1.5),
       col = c("#E9E5DC", "#126049"), legend = FALSE)
  points(obs$decimalLongitude, obs$decimalLatitude, pch = 21, bg = "white", cex = 0.6)
}
draw_maps()
```

![The same landscape shown as a continuous score and a binary
classification. Dots mark the records used for fitting. Dark green cells
meet the cutoff.](simple-sdm_files/figure-html/maps-1.png)

The same landscape shown as a continuous score and a binary
classification. Dots mark the records used for fitting. Dark green cells
meet the cutoff.

How sensitive is the result to the cutoff? Compare the number of
suitable cells with the share of records retained. A higher cutoff can
exclude more cells even when it removes only a few records.

``` r

compare_cutoff <- function(column) {
  binary <- threshold_suitability(suitability, cutoffs, threshold = column)
  selected <- values(binary, mat = FALSE)
  data.frame(
    rule = column,
    cutoff = round(cutoffs[[column]], 3),
    suitable_cells = sum(selected == 1, na.rm = TRUE),
    records_retained = sum(selected[cells] == 1)
  )
}
comparison <- do.call(rbind, lapply(c("Thres_99", "Thres_95", "Thres_90"),
                                    compare_cutoff))
comparison
```

    ##       rule cutoff suitable_cells records_retained
    ## 1 Thres_99  0.142            957               79
    ## 2 Thres_95  0.192            843               76
    ## 3 Thres_90  0.312            656               72

``` r

stopifnot(all(diff(comparison$suitable_cells) <= 0))
```

At the default cutoff, 76 of 80 records fall inside the green area.
Changing the rule from `Thres_95` to `Thres_90` removes 187 cells. The
continuous predictions stay the same.

These geographic cells differ in area. To calculate square kilometres,
sum the areas of selected cells instead of multiplying by a fixed area.

``` r

area <- cellSize(suitable, unit = "km")
global(area * suitable, "sum", na.rm = TRUE)
```

    ##           sum
    ## area 3692.963

## Use your own observations

Replace `obs` with a table for one species using the same three columns.
Provide longitude and latitude in decimal degrees (WGS84). Remove
duplicate records in the same grid cell when they reflect repeated
sampling. Replace `predictors` with the path to a multilayer raster with
named predictors. Pass the same categorical layer names to both fitting
and prediction.

Here is a template for a CSV containing one species and a GeoTIFF with a
categorical layer called `landuse`. Set `categories <- NULL` if every
predictor is continuous. Check predictor ranges after reading the file.
If you combine integer land-use codes and continuous data in one
GeoTIFF, use a floating-point type such as `datatype = "FLT4S"` in
[`writeRaster()`](https://rspatial.github.io/terra/reference/writeRaster.html)
to preserve fractional values. A layer that becomes constant can prevent
the model from fitting.

``` r

records <- read.csv("occurrences.csv")
stopifnot(all(c("species", "decimalLongitude", "decimalLatitude") %in% names(records)))
records <- records[complete.cases(records[c("species", "decimalLongitude",
                                           "decimalLatitude")]), ]
stopifnot(length(unique(records$species)) == 1L)
layers <- "environment.tif"
minmax(rast(layers), compute = TRUE)
categories <- "landuse"
set.seed(42)
fit <- FitSpeciesModels(records, file = layers, categorical = categories)
stopifnot(inherits(fit[[1]], "maxnet"))
prediction <- PredictSuitability(fit, file = layers, categorical = categories)
plot(prediction)
```

For real analyses, consider whether the background represents the area
the species could reach. Reserve spatially separated records **before**
fitting and choosing a cutoff, then evaluate predictions on those
held-out records. The example above reuses the training records only to
illustrate calibration.

To save the two maps from the simulated example, choose new file names
in a writable directory.

``` r

writeRaster(suitability, "plant-suitability.tif")
writeRaster(suitable, "plant-suitable-cells.tif")
```

For multiple species, dispersal masks and projection audits, see
[`vignette("how_to_use", package = "SpeciesPoolR")`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/articles/how_to_use.md).
