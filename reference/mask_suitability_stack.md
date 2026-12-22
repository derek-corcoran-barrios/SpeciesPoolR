# Mask a Multi-Species Suitability Stack by Per-Species Buffers

Applies
[`mask_suitability()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/mask_suitability.md)
species by species to a multi-layer suitability stack (e.g. one
scenario's full stack from
[`PredictScenarios()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/PredictScenarios.md)),
matching each layer to its own buffer via the buffer's own `species`
attribute, not list position or names.

## Usage

``` r
mask_suitability_stack(Suitability, buffer)
```

## Arguments

- Suitability:

  A multi-layer `SpatRaster`, one layer per species, layer-named by
  species.

- buffer:

  A list of per-species dispersal-buffer `SpatVector`s, as produced by
  [`make_buffer()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/make_buffer.md).

## Value

A `SpatRaster`, same shape as `Suitability`, masked per
[`mask_suitability()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/mask_suitability.md).
A species with no buffer gets 0 wherever `Suitability` had data, `NA`
elsewhere.

## Examples

``` r
r <- terra::rast(nrows = 2, ncols = 2, vals = c(1, 0, 1, 1))
names(r) <- "A"
obs <- data.frame(species = "A", genus = "A", family = "F",
                  decimalLongitude = c(10, 11, 10, 11),
                  decimalLatitude = c(55, 55, 56, 56))
mask_suitability_stack(r, list(make_buffer(obs)))
#> class       : SpatRaster
#> size        : 2, 2, 1  (nrow, ncol, nlyr)
#> resolution  : 180, 90  (x, y)
#> extent      : -180, 180, -90, 90  (xmin, xmax, ymin, ymax)
#> coord. ref. : lon/lat WGS 84 (CRS84) (OGC:CRS84)
#> source(s)   : memory
#> name        : A
#> min value   : 0
#> max value   : 0
```
