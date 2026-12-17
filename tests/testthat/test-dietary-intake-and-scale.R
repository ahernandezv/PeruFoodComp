test_that("Dietary linkage, intake calculation, summaries, QC, and coverage work accurately", {
  recall <- data.frame(
    participant_id = c("P1", "P1", "P2", "P2"),
    day = c(1L, 1L, 1L, 1L),
    meal = c("Desayuno", "Almuerzo", "Desayuno", "Almuerzo"),
    food_name = c(
      "Kiwicha, achita o achis o amaranto",
      "Cebiche de pescado",
      "Pollo, sangre de, sancochada sin sal",
      "Item inexistente xyz"
    ),
    grams = c(100, 200, 100, 50),
    stringsAsFactors = FALSE
  )

  m <- food_match(recall, food_col = "food_name")
  expect_equal(m$match_status[1L], "exact_name")
  expect_equal(m$matched_record_id[1L], "A1")
  # Ambiguous dish never auto-assigned!
  expect_equal(m$match_status[2L], "ambiguous_name")
  expect_true(is.na(m$matched_record_id[2L]))
  expect_equal(m$match_status[4L], "unmatched")

  # Warning when calculating intake with unlinked records
  expect_warning(intk_partial <- intake_calculate(m), "could not be linked")
  cov <- intake_coverage(intk_partial)
  expect_equal(sum(cov$linkage_coverage$n_records), 4L)

  # Manual override resolves ambiguity cleanly
  m_fixed <- food_match(
    recall[1:3, ],
    food_col = "food_name",
    manual_map = c("Cebiche de pescado" = "SE25_C")
  )
  expect_true(all(!is.na(m_fixed$matched_record_id)))

  intk <- intake_calculate(m_fixed, meal_col = "meal")
  # Still warns on intake_summary because Kiwicha has NA sodium/folate in TPCA 2023!
  expect_warning(pday <- intake_summary(intk, by = "person_day"), "missing nutrient")
  expect_equal(nrow(pday), 2L)

  pers <- suppressWarnings(intake_summary(intk, by = "person"))
  samp <- suppressWarnings(intake_summary(intk, by = "sample", nutrients = c("energy_kcal", "iron")))
  expect_equal(nrow(samp), 2L)

  grps <- intake_groups(intk, by = "sample")
  expect_equal(round(sum(grps$pct_grams), 0), 100)

  srcs <- intake_sources(intk, nutrient = "iron")
  expect_equal(round(tail(srcs$cumulative_pct, 1L), 0), 100)

  dens <- intake_density(intk, per_kcal = 1000, by = "person_day", nutrients = "iron")
  expect_equal(nrow(dens), 2L)

  # QC screening catches extreme portions and missing/zero quantities
  qc_bad <- data.frame(
    participant_id = c("P1", NA, "P2"),
    day = c(1, 1, 1),
    food_code = c("A 1", "A 1", "D 1"),
    grams = c(0, 50, 2000)
  )
  qc_res <- intake_check(qc_bad)
  expect_gt(sum(qc_res$summary$n_flagged), 0L)
})

test_that("Large epidemiological dataset (25,000 recall rows) processes rapidly and accurately", {
  set.seed(42)
  sample_codes <- c("A 1", "A 3", "A 56", "B 1", "C 5", "E 32", "F 29", "F 83", "G 14", "T 2", "U 3", "SE1_A")
  n_big <- 25000L
  big_recall <- data.frame(
    participant_id = sprintf("SUBJ%04d", sample.int(1250L, n_big, replace = TRUE)),
    day = sample.int(2L, n_big, replace = TRUE),
    food_code = sample(sample_codes, n_big, replace = TRUE),
    grams = round(runif(n_big, min = 20, max = 250), 1),
    stringsAsFactors = FALSE
  )

  t0 <- proc.time()[["elapsed"]]
  big_intk <- intake_calculate(big_recall)
  big_sum <- suppressWarnings(intake_summary(big_intk, by = "person_day",
                                             nutrients = c("energy_kcal", "protein", "iron", "calcium")))
  elapsed <- proc.time()[["elapsed"]] - t0

  expect_equal(nrow(big_intk), n_big)
  expect_true(all(big_intk$.linked))
  expect_gt(nrow(big_sum), 1000L)
  expect_lt(elapsed, 15)
})
