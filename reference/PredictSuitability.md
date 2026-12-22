# Predict Habitat Suitability From Already-Fitted Models

Predicts habitat suitability across every cell of an environmental
raster stack, using models that were already fit by
[`FitSpeciesModels()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/FitSpeciesModels.md).
Pass the current land-use raster for a baseline prediction, or a
hypothetical scenario raster (same layers, different values) to see how
suitability would shift under that scenario – same models either time,
so any difference reflects the land-use change itself, not modeling
noise.

## Usage

``` r
PredictSuitability(Models, file, categorical = NULL, blocks_in_memory = 4L)
```

## Arguments

- Models:

  A named list of fitted `maxnet` models (or `NULL` entries), as
  produced by
  [`FitSpeciesModels()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/FitSpeciesModels.md).

- file:

  A path (or vector of paths) to the raster layer(s) to predict onto, or
  an already-loaded `SpatRaster` (e.g. one scenario pulled out of a
  `SpatRasterCollection`). Must have the same layer names (and, for
  categorical layers, comparable categories) as the raster used to fit
  the models.

- categorical:

  Optional character vector naming which layer(s) are categorical. See
  [`SampleEnv()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/SampleEnv.md).

- blocks_in_memory:

  Positive integer passed to the internal block-based raster predictor.
  Default `4L`. Lower-memory systems can increase this value to request
  smaller processing blocks.

## Value

A multi-layer `SpatRaster`, one layer per species (named by species),
each cell holding predicted habitat suitability (0-1). A species whose
model was `NULL` gets a layer filled with 0 rather than being dropped,
so the output always has one layer per input model.

## Examples

``` r
set.seed(17)
training <- data.frame(species = "A", climate = seq_len(400) / 400,
                       Pres = stats::rbinom(400, 1, 0.4))
r <- terra::rast(nrows = 20, ncols = 20, xmin = 9, xmax = 12,
                 ymin = 54, ymax = 57, vals = seq_len(400) / 400)
names(r) <- "climate"
f <- tempfile(fileext = ".tif")
terra::writeRaster(r, f)
PredictSuitability(list(A = ModelSpecies(training)), f)
#> class       : SpatRaster
#> size        : 20, 20, 1  (nrow, ncol, nlyr)
#> resolution  : 0.15, 0.15  (x, y)
#> extent      : 9, 12, 54, 57  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (EPSG:4326)
#> source      : SpeciesPoolR_suitability_1ec064e9ee97.tif
#> name        :        A
#> min value   :  0.13129
#> max value   : 0.787641
unlink(f)
```
