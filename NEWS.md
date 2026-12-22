# SpeciesPoolR development version

* Build an indexed SQLite database of species predictions with
  `build_pool_index()`. Retrieve selected assemblages with `query_pool()`
  and calculate richness, occupied area and neighbour turnover with
  `summarise_pool()`.
* Inspect a generated targets script with `run_workflow(run = FALSE)`.
* Preserve metric names across scenarios and reject ambiguous thresholds.
* Restore authenticated count dispatch and handle alternative GBIF facet
  responses. Exclude missing species names during occurrence validation.
* Run an offline example in the README and introductory vignette.
