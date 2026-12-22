# Predict a maxnet model onto a raster stack in bounded-memory blocks

Reads the environmental raster a block at a time, converts only that
block to the tabular representation required by `predict.maxnet()`, and
writes predictions immediately to a file-backed raster. This keeps peak
memory bounded by the selected block size instead of the total number of
raster cells.

## Usage

``` r
predict_maxnet_raster(
  Env,
  Mod,
  type = "cloglog",
  filename = "",
  overwrite = TRUE,
  blocks_in_memory = 4L
)
```

## Arguments

- Env:

  The environmental `SpatRaster` stack (already prepared with any
  categorical layers marked via
  [`terra::as.factor()`](https://rspatial.github.io/terra/reference/is.bool.html)).

- Mod:

  A fitted `maxnet` model.

- type:

  Prediction type passed to `predict.maxnet()`. Default `"cloglog"`.

- filename:

  Optional output filename. If `""`, a temporary GeoTIFF is created.
  Supplying a filename is useful when the caller wants to manage the
  prediction file explicitly.

- overwrite:

  Logical passed to
  [`terra::writeStart()`](https://rspatial.github.io/terra/reference/readwrite.html).

- blocks_in_memory:

  Positive integer passed as `n` to
  [`terra::blocks()`](https://rspatial.github.io/terra/reference/readwrite.html).
  It represents the approximate number of copies of the input data that
  may be needed in memory while choosing a block size. Default `4L`.

## Value

A file-backed, single-layer `SpatRaster` of predicted values, with `NA`
in cells that did not have a complete, model-compatible predictor
vector.

## Details

`terra::readValues(..., dataframe = TRUE)` is used deliberately so that
categorical raster layers are returned with their category labels.
Factor predictors are then aligned explicitly to the levels stored in
the fitted `maxnet` model. Cells with an incomplete predictor vector,
including a categorical value not seen during model fitting, are written
as `NA`.
