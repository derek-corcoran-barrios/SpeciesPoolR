# Species Richness and Phylogenetic Diversity Data

A dataset containing species richness and phylogenetic diversity results
along with associated land use information.

## Usage

``` r
Richness_PD
```

## Format

A data frame with 26,433 rows and 4 variables:

- PD:

  Numeric. The Phylogenetic Diversity calculated with the `picante` R
  package.

- SR:

  Integer. The Species Richness calculated with the `picante` R package.

- cell:

  Numeric. The cell index in the raster.

- Landuse:

  Character. The type of land use associated with the cell (e.g.,
  "ForestDryPoor").

## Source

Derek Corcoran, SpeciesPoolR repository, `data-raw/Richness_PD.csv` and
its preparation script (MIT licence). Cell identifiers are stored as
doubles to preserve values above the 32-bit integer limit. Use `cell` to
join the two example tables.

## Examples

``` r
  data(Richness_PD)
  head(Richness_PD)
#>   PD SR cell       Landuse
#> 1  0  1   10 ForestDryPoor
#> 2  0  1   13 ForestDryPoor
#> 3  0  1   24 ForestDryPoor
#> 4  0  1   28 ForestDryPoor
#> 5  0  1   57 ForestDryPoor
#> 6  0  1   88 ForestDryPoor
```
