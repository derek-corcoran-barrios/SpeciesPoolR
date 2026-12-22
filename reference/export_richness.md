# Export Species Richness to Cloud-Optimized GeoTIFF

This function takes a data.table of species richness results and a path
to a raster template. It generates a `SpatRaster` object using the
`terra` package, populates it with the species richness values, and
writes the result out as a Cloud-Optimized GeoTIFF.

## Usage

``` r
export_richness(Results, path)
```

## Arguments

- Results:

  Data frame with one `Landuse`, unique `cell` numbers and a numeric
  `SR` column. Supply only cells within the grid.

- path:

  Path to a single-layer raster template.

## Value

The output path under `Results/Richness`. Existing files are
overwritten.

## Examples

``` r
if (interactive()) {
  # Writes under Results in the current directory.
  f <- system.file("ex/LU.tif", package = "SpeciesPoolR")
  export_richness(data.frame(cell = 1, Landuse = "meadow", SR = 1), f)
}
```
