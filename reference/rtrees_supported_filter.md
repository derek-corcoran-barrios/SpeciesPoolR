# Filter for Species Covered by rtrees Megatrees

Returns a [`quote()`](https://rdrr.io/r/base/substitute.html)d filter
expression (for `get_data(file, filter = ...)`, same convention as any
other manual filter) that keeps only species in taxonomic groups
[`rtrees::get_tree()`](https://daijiang.github.io/rtrees/reference/get_tree.html)
can currently build a phylogeny for: plants, and among animals, birds,
mammals, amphibians, reptiles, cartilaginous fish, bony fish, bees, and
butterflies. See
[`rtrees::taxa_supported`](https://daijiang.github.io/rtrees/reference/taxa_supported.html)
for the authoritative, currently-installed group list – this filter
should be kept in sync with it by hand, since it can't be queried from
inside a [`quote()`](https://rdrr.io/r/base/substitute.html)d
expression. The expression uses the lower-case `kingdom`, `class`, and
`family` columns emitted by
[`Clean_Taxa()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/Clean_Taxa.md).

## Usage

``` r
rtrees_supported_filter()
```

## Value

A [`quote()`](https://rdrr.io/r/base/substitute.html)d filter
expression, meant to be passed directly:
`get_data(file, filter = rtrees_supported_filter())`.

## Details

Bees and butterflies aren't full taxonomic ranks in GBIF's backbone (a
`Class`/`Order` filter can't isolate them the way it can for
vertebrates), so they're matched by family instead: bee families are the
superfamily Anthophila (Andrenidae, Apidae, Colletidae, Halictidae,
Megachilidae, Melittidae, Stenotritidae); butterfly families are the
superfamily Papilionoidea (Papilionidae, Pieridae, Nymphalidae,
Lycaenidae, Hesperiidae, Riodinidae).

Everything else – all fungi, and most insects (beetles, flies, non-bee
Hymenoptera, non-butterfly Lepidoptera, true bugs), arachnids, and other
invertebrates – is excluded here, since `rtrees` has no megatree for
them yet. For a typical multi-taxon species list, that excluded set is
usually most of the list by species count, not a minority.

## Examples

``` r
rtrees_supported_filter()
#> kingdom == "Plantae" | class == "Aves" | class == "Mammalia" | 
#>     class == "Amphibia" | class == "Squamata" | order == "Squamata" | 
#>     class == "Chondrichthyes" | class %in% c("Actinopterygii", 
#>     "Sarcopterygii") | family %in% c("Andrenidae", "Apidae", 
#>     "Colletidae", "Halictidae", "Megachilidae", "Melittidae", 
#>     "Stenotritidae") | family %in% c("Papilionidae", "Pieridae", 
#>     "Nymphalidae", "Lycaenidae", "Hesperiidae", "Riodinidae")
```
