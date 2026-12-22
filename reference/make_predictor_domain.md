# Construct the common valid predictor domain

Construct the common valid predictor domain

## Usage

``` r
make_predictor_domain(predictors)
```

## Arguments

- predictors:

  A
  [`terra::SpatRaster`](https://rspatial.github.io/terra/reference/SpatRaster-class.html)
  or path vector readable by
  [`terra::rast()`](https://rspatial.github.io/terra/reference/rast.html).

## Value

A single-layer `SpatRaster` containing `1` where every predictor is
non-missing and `NA` elsewhere.
