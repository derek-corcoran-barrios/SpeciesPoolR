# Build Land-Use Scenario Rasters by Recoding a Category (Convenience Helper)

A convenience for the simple case: mechanically recoding one land-use
category into alternatives on a raster that's already at the right
extent (e.g. testing/demo purposes). For a real analysis with
externally-produced scenarios or a larger source extent that needs
cropping to a study area, use
[`load_scenario_collection()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/load_scenario_collection.md)
instead.

## Usage

``` r
make_landuse_scenarios(file, old_value, new_value, name)
```

## Arguments

- file:

  Path to the baseline land-use raster.

- old_value:

  The raw category code to replace (e.g. Agriculture).

- new_value:

  Numeric vector of replacement category codes, one per scenario.

- name:

  Character vector of scenario names, same length as `new_value`, used
  as each scenario's layer name (so `categorical` matching still works
  downstream).

## Value

A `SpatRasterCollection`, one member per scenario.

## Examples

``` r
r <- terra::rast(nrows = 2, ncols = 2, vals = c(1, 0, 1, 1))
names(r) <- "A"
f <- tempfile(fileext = ".tif")
terra::writeRaster(r, f)
make_landuse_scenarios(f, 1, c(2, 3), c("wet", "dry"))
#> class       : SpatRasterCollection
#> length      : 2
#> nrow        : 2, 2
#> ncol        : 2, 2
#> nlyr        : 1, 1
#> extent      : -180, 180, -90, 90  (xmin, xmax, ymin, ymax)
#> crs (first) : lon/lat WGS 84 (EPSG:4326)
#> names       : wet, dry
unlink(f)
```
