# Write Cloud-Optimized GeoTIFF (COG)

Writes a `SpatRaster` using GDAL's Cloud Optimized GeoTIFF driver.

## Usage

``` r
write_cog(SpatRaster, Name)
```

## Arguments

- SpatRaster:

  A `SpatRaster` to write out.

- Name:

  Output file path, including the `.tif` extension.

## Value

Invisibly, a file-backed `SpatRaster`.

## Examples

``` r
r <- terra::rast(nrows = 2, ncols = 2, vals = c(1, 0, 1, 1))
names(r) <- "A"
f <- tempfile(fileext = ".tif")
write_cog(r, f)
unlink(f)
```
