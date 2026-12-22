# Pipeline template for run_workflow(). The double exclamation marks
# inject validated parameters when targets writes the standalone script.
{
  Sys.setenv(
    OMP_NUM_THREADS = "1",
    OPENBLAS_NUM_THREADS = "1",
    MKL_NUM_THREADS = "1",
    VECLIB_MAXIMUM_THREADS = "1"
  )

  steps <- SpeciesPoolR::workflow_steps()
  controller_compute <- crew::crew_controller_local(
    name = "compute",
    workers = !!workers,
    tasks_max = 50L
  )
  controller_gbif <- crew::crew_controller_local(
    name = "gbif",
    workers = !!gbif_workers
  )
  controller_reduce <- crew::crew_controller_local(
    name = "reduce",
    workers = !!reduce_workers
  )
  controller_tree <- crew::crew_controller_local(
    name = "tree",
    workers = 1L
  )

  targets::tar_option_set(
    packages = c(
      "SpeciesPoolR",
      "crew",
      "dplyr",
      "readr",
      "terra"
    ),
    error = !!error,
    seed = !!seed,
    garbage_collection = 1,
    controller = crew::crew_controller_group(
      controller_compute,
      controller_gbif,
      controller_reduce,
      controller_tree
    ),
    resources = targets::tar_resources(
      crew = targets::tar_resources_crew(controller = "compute")
    )
  )

  study_area_target <- if (is.null(!!shapefile)) {
    targets::tar_target(Study_area_file, NULL)
  } else {
    targets::tar_target(
      Study_area_file,
      !!shapefile,
      format = "file"
    )
  }

  list(
    targets::tar_target(Taxa_file, !!file_path, format = "file"),
    targets::tar_target(
      Current_predictors,
      !!predictors,
      format = "file"
    ),
    study_area_target,
    targets::tar_target(
      Data,
      {
        out <- steps$prepare_taxa(Taxa_file)
        out <- dplyr::filter(out, !!filter_expression)
        steps$apply_scope(
          out,
          groups = !!groups,
          terrestrial_only = !!terrestrial_only
        )
      }
    ),
    targets::tar_target(
      Count_Presences,
      SpeciesPoolR::count_presences_simple(
        Data,
        country = !!country,
        shapefile = Study_area_file,
        retries = !!retries,
        verbose = TRUE
      )
    ),
    targets::tar_target(
      Eligible_taxa,
      {
        counts <- as.data.frame(Count_Presences)
        counts <- counts[!duplicated(counts$species), c("species", "N")]
        out <- dplyr::inner_join(Data, counts, by = "species")
        out <- out[
          is.finite(out$N) & out$N >= !!minimum_count,
          ,
          drop = FALSE
        ]
        out[order(out$rtrees_group, out$N, out$species), , drop = FALSE]
      }
    ),
    targets::tar_target(
      Selected_taxa,
      {
        out <- steps$systematic_group_sample(
          Eligible_taxa,
          groups = !!groups,
          number_per_group = !!species_per_group
        )
        if (nrow(out) < !!minimum_projected_species) {
          stop(
            "Only ", nrow(out),
            " candidate species were selected; at least ",
            !!minimum_projected_species, " are required.",
            call. = FALSE
          )
        }
        out
      }
    ),
    targets::tar_target(
      Selection_file,
      {
        path <- file.path(
          !!audit_output_root,
          "selected_taxa.csv"
        )
        dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
        readr::write_csv(Selected_taxa, path)
        path
      },
      format = "file"
    ),
    targets::tar_target(
      Selection_audit_file,
      {
        available <- dplyr::count(
          Eligible_taxa,
          rtrees_group,
          name = "eligible_species"
        )
        selected <- dplyr::count(
          Selected_taxa,
          rtrees_group,
          name = "selected_species"
        )
        audit <- dplyr::full_join(
          available,
          selected,
          by = "rtrees_group"
        )
        audit$eligible_species[is.na(audit$eligible_species)] <- 0L
        audit$selected_species[is.na(audit$selected_species)] <- 0L
        path <- file.path(
          !!audit_output_root,
          "selection_audit.csv"
        )
        dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
        readr::write_csv(audit, path)
        path
      },
      format = "file"
    ),
    targets::tar_target(
      Species,
      Selected_taxa$species,
      iteration = "vector"
    ),
    targets::tar_target(
      Presences_raw,
      steps$get_presences_with_retry(
        Species,
        country = !!country,
        shapefile = Study_area_file,
        limit = !!limit,
        retries = !!retries
      ),
      pattern = map(Species),
      iteration = "list",
      error = "null",
      resources = targets::tar_resources(
        crew = targets::tar_resources_crew(controller = "gbif")
      )
    ),
    targets::tar_target(
      Valid_Presences,
      {
        out <- steps$validate_presence_branches(
          Presences_raw,
          Species,
          minimum_records = !!minimum_records
        )
        if (length(out) < !!minimum_projected_species) {
          stop(
            "Only ", length(out),
            " species retained valid occurrence data; at least ",
            !!minimum_projected_species, " are required.",
            call. = FALSE
          )
        }
        out
      },
      iteration = "list"
    ),
    targets::tar_target(
      Presence_audit,
      steps$presence_audit(
        Presences_raw,
        Species,
        Valid_Presences,
        Selected_taxa
      )
    ),
    targets::tar_target(
      Species_file_index,
      steps$species_file_index(
        names(Valid_Presences)
      )
    ),
    targets::tar_target(
      Presence_audit_file,
      {
        path <- file.path(
          !!audit_output_root,
          "presence_audit.csv"
        )
        dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
        readr::write_csv(Presence_audit, path)
        path
      },
      format = "file"
    ),
    geotargets::tar_terra_vect(
      Buffer,
      SpeciesPoolR::make_buffer(Valid_Presences, dist = !!dist),
      pattern = map(Valid_Presences)
    ),
    targets::tar_target(
      SpeciesModels,
      SpeciesPoolR::FitSpeciesModels(
        Valid_Presences,
        file = Current_predictors,
        categorical = !!categorical
      ),
      pattern = map(Valid_Presences),
      iteration = "list"
    ),
    targets::tar_target(
      Model_audit,
      SpeciesPoolR::summarise_model_branches(SpeciesModels)
    ),
    targets::tar_target(
      Current_species_products,
      {
        Species_file_index
        steps$project_current_species(
          models = SpeciesModels,
          presences = Valid_Presences,
          buffer = Buffer,
          predictors = Current_predictors,
          categorical = !!categorical,
          output_root = !!projection_output_root,
          blocks_in_memory = !!projection_blocks_in_memory,
          minimum_complete_presences = !!minimum_records
        )
      },
      pattern = map(SpeciesModels, Valid_Presences, Buffer),
      iteration = "list",
      format = "file",
      retrieval = "worker"
    ),
    targets::tar_target(
      Current_summary,
      steps$read_projection_summaries(
        Current_species_products
      )
    ),
    targets::tar_target(
      Current_status_files,
      steps$collect_product_files(
        Current_species_products,
        "_status.csv"
      ),
      format = "file"
    ),
    targets::tar_target(
      Current_status,
      SpeciesPoolR::read_projection_status(Current_status_files)
    ),
    targets::tar_target(
      Projection_audit,
      SpeciesPoolR::make_projection_audit(
        valid_presences = Valid_Presences,
        model_audit = Model_audit,
        current_summary = Current_summary,
        scenarios = character(),
        projection_statuses = Current_status
      )
    ),
    targets::tar_target(
      Projection_exclusions,
      SpeciesPoolR::projection_exclusions(Projection_audit)
    ),
    targets::tar_target(
      Projection_audit_file,
      {
        path <- file.path(
          !!audit_output_root,
          "projection_audit.csv"
        )
        dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
        readr::write_csv(Projection_audit, path)
        path
      },
      format = "file"
    ),
    targets::tar_target(
      Current_paths,
      SpeciesPoolR::select_projection_paths(
        projection_summary = Current_summary,
        model_audit = Model_audit,
        scenario = "current",
        exclusions = Projection_exclusions
      )
    ),
    targets::tar_target(
      Projected_taxa,
      {
        out <- Selected_taxa[
          Selected_taxa$species %in% names(Current_paths),
          ,
          drop = FALSE
        ]
        out$binary_path <- unname(Current_paths[
          match(out$species, names(Current_paths))
        ])
        if (nrow(out) < !!minimum_projected_species) {
          stop(
            "Only ", nrow(out),
            " species projected successfully; at least ",
            !!minimum_projected_species, " are required.",
            call. = FALSE
          )
        }
        out
      }
    ),
    targets::tar_target(
      Metric_groups,
      {
        counts <- table(Projected_taxa$rtrees_group)
        groups_with_trees <- names(counts)[counts >= 2L]
        if (length(groups_with_trees) < !!minimum_pd_groups) {
          stop(
            "Only ", length(groups_with_trees),
            " rtrees groups retained at least two projected species; ",
            "at least ", !!minimum_pd_groups, " are required.",
            call. = FALSE
          )
        }
        sort(groups_with_trees)
      },
      iteration = "vector"
    ),
    targets::tar_target(
      Group_taxa,
      Projected_taxa[
        Projected_taxa$rtrees_group == Metric_groups,
        c(
          "species",
          "genus",
          "family",
          "rtrees_group",
          "N",
          "binary_path"
        ),
        drop = FALSE
      ],
      pattern = map(Metric_groups),
      iteration = "list"
    ),
    targets::tar_target(
      Group_paths,
      stats::setNames(Group_taxa$binary_path, Group_taxa$species),
      pattern = map(Group_taxa),
      iteration = "list"
    ),
    targets::tar_target(
      Phylo_tree,
      SpeciesPoolR::build_rtrees_tree(
        species = Group_taxa[, c("species", "genus", "family")],
        group = Metric_groups,
        tree_index = !!tree_index,
        scenario = "at_basal_node",
        show_grafted = FALSE,
        progress = "none"
      ),
      pattern = map(Group_taxa, Metric_groups),
      iteration = "list",
      resources = targets::tar_resources(
        crew = targets::tar_resources_crew(controller = "tree")
      )
    ),
    targets::tar_target(
      Tree_coverage,
      {
        out <- SpeciesPoolR::audit_tree_coverage(
          species = Group_taxa$species,
          Tree = Phylo_tree,
          group = Metric_groups
        )
        if (any(!out$matched)) {
          stop(
            "Tree coverage is incomplete for `", Metric_groups, "`: ",
            paste(out$species[!out$matched], collapse = ", "),
            call. = FALSE
          )
        }
        out
      },
      pattern = map(Group_taxa, Phylo_tree, Metric_groups),
      iteration = "list"
    ),
    targets::tar_target(
      Tree_coverage_file,
      {
        path <- file.path(
          !!audit_output_root,
          "tree_coverage.csv"
        )
        dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
        readr::write_csv(dplyr::bind_rows(Tree_coverage), path)
        path
      },
      format = "file"
    ),
    targets::tar_target(
      Richness_all_file,
      {
        path <- file.path(!!metric_output_root, "Richness_all.tif")
        result <- SpeciesPoolR::sum_binary_files_tree(
          paths = Current_paths,
          predictors = Current_predictors,
          filename = path,
          name = "Richness_all",
          chunk_size = !!metric_chunk_size
        )
        steps$raster_output_path(result, path)
      },
      format = "file",
      resources = targets::tar_resources(
        crew = targets::tar_resources_crew(controller = "reduce")
      )
    ),
    targets::tar_target(
      Richness_group_file,
      {
        path <- file.path(
          !!metric_output_root,
          paste0("Richness_", Metric_groups, ".tif")
        )
        result <- SpeciesPoolR::sum_binary_files_tree(
          paths = Group_paths,
          predictors = Current_predictors,
          filename = path,
          name = paste0("Richness_", Metric_groups),
          chunk_size = !!metric_chunk_size
        )
        steps$raster_output_path(result, path)
      },
      pattern = map(Group_paths, Metric_groups),
      iteration = "vector",
      format = "file",
      resources = targets::tar_resources(
        crew = targets::tar_resources_crew(controller = "reduce")
      )
    ),
    targets::tar_target(
      Range_weights,
      SpeciesPoolR::calc_range_weights_files(
        paths = Current_paths,
        template = Current_predictors,
        unit = "km2",
        align = "error",
        verbose = TRUE
      ),
      resources = targets::tar_resources(
        crew = targets::tar_resources_crew(controller = "reduce")
      )
    ),
    targets::tar_target(
      Range_weights_file,
      {
        path <- file.path(
          !!audit_output_root,
          "range_weights.csv"
        )
        dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
        readr::write_csv(Range_weights, path)
        path
      },
      format = "file"
    ),
    targets::tar_target(
      RangeRarity_all_file,
      {
        path <- file.path(
          !!metric_output_root,
          "RangeRarity_all.tif"
        )
        result <- SpeciesPoolR::calc_range_rarity_files(
          paths = Current_paths,
          Weights = Range_weights,
          template = Current_predictors,
          filename = path,
          name = "RangeRarity_all",
          output = "cell_contribution",
          chunk_size = !!metric_chunk_size,
          align = "error",
          verbose = TRUE
        )
        steps$raster_output_path(result, path)
      },
      format = "file",
      resources = targets::tar_resources(
        crew = targets::tar_resources_crew(controller = "reduce")
      )
    ),
    targets::tar_target(
      RangeRarity_group_file,
      {
        path <- file.path(
          !!metric_output_root,
          paste0("RangeRarity_", Metric_groups, ".tif")
        )
        result <- SpeciesPoolR::calc_range_rarity_files(
          paths = Group_paths,
          Weights = Range_weights,
          template = Current_predictors,
          filename = path,
          name = paste0("RangeRarity_", Metric_groups),
          output = "cell_contribution",
          chunk_size = !!metric_chunk_size,
          align = "error",
          verbose = TRUE
        )
        steps$raster_output_path(result, path)
      },
      pattern = map(Group_paths, Metric_groups),
      iteration = "vector",
      format = "file",
      resources = targets::tar_resources(
        crew = targets::tar_resources_crew(controller = "reduce")
      )
    ),
    targets::tar_target(
      PD_group_file,
      {
        path <- file.path(
          !!metric_output_root,
          paste0("PD_", Metric_groups, ".tif")
        )
        result <- SpeciesPoolR::calc_pd_files(
          paths = Group_paths,
          Tree = Phylo_tree,
          template = Current_predictors,
          filename = path,
          name = paste0("PD_", Metric_groups),
          include_root = FALSE,
          unmatched = "error",
          align = "error",
          max_cells_per_block = !!pd_max_cells_per_block,
          verbose = TRUE
        )
        steps$raster_output_path(result, path)
      },
      pattern = map(Group_paths, Phylo_tree, Metric_groups),
      iteration = "vector",
      format = "file",
      resources = targets::tar_resources(
        crew = targets::tar_resources_crew(controller = "reduce")
      )
    ),
    targets::tar_target(
      PD_group_stats,
      {
        raster_stats <- terra::global(
          terra::rast(PD_group_file),
          fun = c("min", "mean", "max", "sum"),
          na.rm = TRUE
        )
        data.frame(
          rtrees_group = Metric_groups,
          species = nrow(Group_taxa),
          min = raster_stats$min[[1L]],
          mean = raster_stats$mean[[1L]],
          max = raster_stats$max[[1L]],
          sum = raster_stats$sum[[1L]],
          file = PD_group_file,
          stringsAsFactors = FALSE
        )
      },
      pattern = map(PD_group_file, Metric_groups, Group_taxa),
      iteration = "list"
    ),
    targets::tar_target(
      PD_group_stats_file,
      {
        path <- file.path(
          !!audit_output_root,
          "pd_group_stats.csv"
        )
        dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
        readr::write_csv(dplyr::bind_rows(PD_group_stats), path)
        path
      },
      format = "file"
    ),
    targets::tar_target(
      Workflow_audit,
      {
        richness_stats <- terra::global(
          terra::rast(Richness_all_file),
          fun = c("min", "mean", "max"),
          na.rm = TRUE
        )
        rarity_stats <- terra::global(
          terra::rast(RangeRarity_all_file),
          fun = c("min", "mean", "max", "sum"),
          na.rm = TRUE
        )
        positive_ranges <- sum(
          is.finite(Range_weights$range_size) &
            Range_weights$range_size > 0
        )
        rarity_difference <-
          rarity_stats$sum[[1L]] - positive_ranges
        coverage <- dplyr::bind_rows(Tree_coverage)

        data.frame(
          selected_candidates = nrow(Selected_taxa),
          valid_presence_species = length(Valid_Presences),
          successful_models = sum(Model_audit$model_ok, na.rm = TRUE),
          projected_species = length(Current_paths),
          rtrees_groups = length(unique(Projected_taxa$rtrees_group)),
          pd_groups = length(Metric_groups),
          complete_tree_coverage = all(coverage$matched),
          richness_min = richness_stats$min[[1L]],
          richness_mean = richness_stats$mean[[1L]],
          richness_max = richness_stats$max[[1L]],
          positive_range_species = positive_ranges,
          total_range_rarity_contribution = rarity_stats$sum[[1L]],
          range_rarity_difference = rarity_difference,
          range_rarity_identity_ok = abs(rarity_difference) <=
            1e-6 * max(1, positive_ranges),
          pd_group_rasters = length(PD_group_file),
          richness_group_rasters = length(Richness_group_file),
          rarity_group_rasters = length(RangeRarity_group_file),
          stringsAsFactors = FALSE
        )
      }
    ),
    targets::tar_target(
      Workflow_audit_file,
      {
        path <- file.path(
          !!audit_output_root,
          "workflow_audit.csv"
        )
        dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
        readr::write_csv(Workflow_audit, path)
        path
      },
      format = "file"
    )
  )
}
