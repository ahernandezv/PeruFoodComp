test_that("Exploratory statistics, redundancy checks, PCA, and clustering behave properly", {
  st <- food_stats(nutrients = c("protein", "iron"), groups = c("A", "F"))
  expect_equal(nrow(st), 4L)

  pct <- food_percentiles(c("energy_kcal", "iron"), probs = c(0.25, 0.5, 0.75))
  expect_equal(nrow(pct), 2L)
  expect_true(all(c("p25", "p50", "p75") %in% names(pct)))

  # Redundant variable exclusion (energy_kcal + energy_kj) triggers informative message
  expect_message(
    cr <- food_correlation(c("energy_kcal", "energy_kj", "protein", "fat")),
    "Excluded redundant"
  )
  expect_false("energy_kj" %in% colnames(cr$matrix))

  pca <- food_pca(c("protein", "fat", "carbohydrate_total", "fiber", "calcium", "iron", "zinc"))
  expect_s3_class(pca, "tpca_pca")
  expect_equal(round(tail(pca$variance$cumulative_pct, 1L), 1), 100.0)

  set.seed(12345)
  seed_before <- .Random.seed
  cl <- food_cluster(c("protein", "fat", "carbohydrate_total", "fiber", "iron"), k = 4)
  expect_identical(.Random.seed, seed_before)
  expect_s3_class(cl, "tpca_cluster")
  expect_equal(nrow(cl$centroids), 4L)
})

test_that("All 12 scientific ggplot2 visualizations return valid ggplot objects with TPCA attribution", {
  p1  <- plot_food("A 1")
  p2  <- plot_compare(c("A 1", "A 56"), nutrients = c("protein", "iron", "calcium"))
  p3  <- plot_rank("iron", n = 8)
  p4  <- plot_density("protein", groups = c("A", "F", "T"))
  p5  <- plot_heatmap(c("A 1", "A 56", "F 29"))
  p6  <- plot_radar(c("A 1", "A 56", "A 3"))
  p7  <- plot_correlation(c("protein", "fat", "iron", "zinc"))
  p8  <- plot_pca(food_pca(c("protein", "fat", "carbohydrate_total", "iron", "calcium")))
  p9  <- plot_groups()
  p10 <- plot_energy(c("A 1", "T 2"))
  intk <- intake_calculate(data.frame(participant_id = "P1", day = 1, food_code = c("A 1", "F 29"), grams = c(60, 80)))
  p11 <- plot_sources(intk, nutrient = "iron")
  p12 <- plot_missing(by_group = TRUE)

  plots <- list(p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12)
  for (p in plots) {
    expect_s3_class(p, "ggplot")
    expect_match(p$labels$caption, "INS/MINSA/CENAN")
  }
})

test_that("Data quality functions, exports with metadata, citations, and Shiny dashboard work", {
  v <- data_validate()
  expect_equal(v$summary$n_flagged[v$summary$rule == "negative_value"], 0L)
  expect_equal(v$summary$n_flagged[v$summary$rule == "available_cho_exceeds_total"], 2L)

  ms <- data_missing(type = "food")
  expect_equal(nrow(ms), 22L)

  cov <- data_coverage(by = "group")
  expect_equal(nrow(cov), 15L)

  dups <- data_duplicates()
  expect_equal(nrow(dups$duplicate_record_ids), 0L)
  expect_gt(nrow(dups$shared_names_distinct_codes), 0L)

  dict <- data_dictionary("both")
  expect_equal(nrow(dict), 36L)

  en_chk <- data_check_energy()
  expect_true("L31" %in% en_chk$record_id)

  # Export tests (.xlsx, .csv + sidecar, .rds + attribute) strictly inside tempdir() with on.exit cleanup
  expect_error(data_export(head(tpca2023, 5)), "explicitly provided")
  td <- tempfile("tpca_exp_")
  dir.create(td)
  on.exit(unlink(td, recursive = TRUE), add = TRUE)
  f_xlsx <- file.path(td, "sub.xlsx")
  f_csv  <- file.path(td, "sub.csv")
  f_rds  <- file.path(td, "sub.rds")

  data_export(head(tpca2023, 5), f_xlsx)
  expect_true(file.exists(f_xlsx))
  expect_true(all(c("Data", "Attribution_and_Credits", "Variable_Dictionary") %in% openxlsx::getSheetNames(f_xlsx)))

  data_export(head(tpca2023, 5), f_csv)
  expect_true(file.exists(f_csv))
  expect_true(file.exists(file.path(td, "sub_ATTRIBUTION.txt")))

  data_export(head(tpca2023, 5), f_rds)
  rds_obj <- readRDS(f_rds)
  expect_false(is.null(attr(rds_obj, "tpca_attribution")))

  # Citations & attribution metadata
  cit_txt <- food_citation("both", print = FALSE)
  expect_match(cit_txt, "Reyes Garc")
  expect_match(cit_txt, "978-612-310-178-7")
  expect_match(cit_txt, "Hern")

  pkg_cit <- utils::citation("PeruFoodComp")
  expect_gte(length(pkg_cit), 2L)

  # Dashboard initialization test
  app <- run_dashboard(return_app = TRUE)
  expect_s3_class(app, "shiny.appobj")
})
