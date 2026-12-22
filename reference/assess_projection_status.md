# Assess a completed continuous projection and threshold

Converts objective projection checks into one standardized status
record. This function is intended to run inside a current-projection
branch after suitability prediction and threshold creation but before
binary conversion. It automatically flags insufficient
predictor-complete occurrences, an all-missing suitability raster, and a
missing or non-finite threshold.

## Usage

``` r
assess_projection_status(
  suitability,
  thresholds,
  species,
  scenario = "current",
  threshold = "Thres_95",
  complete_presence_records = NA_integer_,
  minimum_complete_presences = 7L
)
```

## Arguments

- suitability:

  A single-layer
  [`terra::SpatRaster`](https://rspatial.github.io/terra/reference/SpatRaster-class.html)
  for one species.

- thresholds:

  A threshold table containing `species` and the requested `threshold`
  column.

- species, scenario:

  Species and scenario represented by the branch.

- threshold:

  Name of the threshold column to inspect.

- complete_presence_records:

  Number of predictor-complete occurrence records used for fitting.

- minimum_complete_presences:

  Minimum acceptable number of complete occurrence records. Default
  `7L`.

## Value

A one-row projection-status record. A `"projected"` result means that
the suitability surface and threshold passed these checks; it does not
itself write the binary or summary products.

## Examples

``` r
r <- terra::rast(nrows = 2, ncols = 2, vals = c(1, 0, 1, 1))
names(r) <- "A"
th <- data.frame(species = "A", Thres_95 = 0.5)
assess_projection_status(r, th, "A")
#>   species scenario    status reason binary_path threshold_path summary_path
#> 1       A  current projected   <NA>        <NA>           <NA>         <NA>
#>   finite_cells complete_presence_records
#> 1            4                        NA
```
