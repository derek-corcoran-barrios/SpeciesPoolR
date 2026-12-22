# SpeciesPoolR 1.0.0

* Use the CRAN release of geotargets. Only the legacy plant helper
  `generate_tree()` needs a separate installation of V.PhyloMaker.

* Build an indexed SQLite database of species predictions with
  `build_pool_index()`. Retrieve selected assemblages with `query_pool()`
  and calculate richness, occupied area and neighbour turnover with
  `summarise_pool()`.
* Inspect a generated targets script with `run_workflow(run = FALSE)`.
* Preserve metric names across scenarios and reject ambiguous thresholds.
* Restore authenticated count dispatch and handle alternative GBIF facet
  responses. Exclude missing species names during occurrence validation.
* Run an offline example in the README and introductory vignette.
* Write Cloud Optimized GeoTIFFs using GDAL's COG driver. Metric exporters
  reject invalid or duplicate cell IDs and mixed land uses. CSV export
  writes one file per species and land use.
