# Contributing to SpeciesPoolR

Please follow the [code of
conduct](https://derek-corcoran-barrios.github.io/SpeciesPoolR/CODE_OF_CONDUCT.md).
Use the [issue
tracker](https://github.com/derek-corcoran-barrios/SpeciesPoolR/issues)
for bug reports and feature ideas. Include the package version,
operating system, a small reproducible example and the expected result.
Replace sensitive coordinates with simulated data and remove
credentials.

## Development

Start a branch from the version you are changing. The file-backed
workflow is developed on `Geotargets`. Install the dependencies from the
project root and run the tests with a fresh R session.

``` r

install.packages(c("remotes", "devtools", "covr"))
remotes::install_deps(dependencies = TRUE)
devtools::document()
devtools::test()
devtools::check()
covr::package_coverage()
```

Use small local fixtures for raster tests. Mock remote services so that
routine tests never submit GBIF downloads. Include a regression test
with each bug fix and document the interpretation of missing values.

Edit function documentation in `R/` and regenerate the Rd files. Edit
the README source in `README.Rmd` and run `devtools::load_all()`
followed by `rmarkdown::render("README.Rmd")`. Run the vignette with
`devtools::build_vignettes()`. Submit the source and generated
documentation in the same pull request. Describe any changes to
numerical outputs, tests run, and any use of generative AI. Check the R
CMD check and rOpenSci pkgcheck results on the pull request.
