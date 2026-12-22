# Species Richness and Rarity Data

A dataset containing species richness results along with associated
Index of Relative Rarity (Irr) and land use information.

## Usage

``` r
Richness_Rar
```

## Format

A data frame with 26,433 rows and 4 variables:

- cell:

  Numeric. The cell index in the raster.

- Irr:

  Numeric. The Index of Relative Rarity calculated with the `rarity` R
  package.

- Richness:

  Integer. The species richness value for the cell.

- Landuse:

  Character. The type of land use associated with the cell (e.g.,
  "ForestDryPoor").

## Source

Derek Corcoran, SpeciesPoolR repository, `data-raw/Richness_Rar.csv` and
its preparation script (MIT licence). Cell identifiers are stored as
doubles to preserve values above the 32-bit integer limit. Use `cell` to
join the two example tables.

## Examples

``` r
  data(Richness_Rar)
  head(Richness_Rar)
#>   cell   Irr Richness       Landuse
#> 1   10 0.108        1 ForestDryPoor
#> 2   13 0.108        1 ForestDryPoor
#> 3   24 0.009        1 ForestDryPoor
#> 4   28 0.009        1 ForestDryPoor
#> 5   57 0.000        1 ForestDryPoor
#> 6   88 0.000        1 ForestDryPoor
```
