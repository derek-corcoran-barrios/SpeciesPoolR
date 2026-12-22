# Access the functions used by generated targets scripts

[`run_workflow()`](https://derek-corcoran-barrios.github.io/SpeciesPoolR/reference/run_workflow.md)
binds this list in the pipeline so workers can use the installed package
without reaching into its private namespace. Regenerate the script after
upgrading the package.

## Usage

``` r
workflow_steps()
```

## Value

A named list of functions for use by the generated script.

## Examples

``` r
names(workflow_steps())
#>  [1] "apply_scope"                "collect_product_files"     
#>  [3] "get_presences_with_retry"   "prepare_taxa"              
#>  [5] "presence_audit"             "project_current_species"   
#>  [7] "raster_output_path"         "read_projection_summaries" 
#>  [9] "species_file_index"         "systematic_group_sample"   
#> [11] "validate_presence_branches"
```
