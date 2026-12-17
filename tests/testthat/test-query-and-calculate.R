test_that("food_search handles case, tildes/accents, tokens, and fuzzy matching", {
  s_with <- food_search("Aj\u00ed charapita")
  s_without <- food_search("aji charapita")
  expect_equal(s_with$record_id, s_without$record_id)
  expect_true("B90" %in% s_without$record_id)

  s_tilde1 <- food_search("pl\u00e1tano verde")
  s_tilde2 <- food_search("PLATANO VERDE")
  expect_equal(s_tilde1$record_id, s_tilde2$record_id)
  expect_true("C78" %in% s_tilde2$record_id)

  # Fuzzy search returns candidate list with scores rather than auto-picking
  s_fuz <- food_search("kinua", groups = "A", fuzzy = TRUE, max_distance = 0.25)
  expect_gt(nrow(s_fuz), 1L)
  expect_true(any(s_fuz$match_type == "fuzzy"))

  # Invalid search inputs
  expect_error(food_search(""), "non-empty")
  expect_error(food_search(NA_character_), "non-empty")
  expect_error(food_search(character(0)), "non-empty")
})

test_that("food_get, food_data, food_filter, food_preparations, and nutrient_info validate inputs", {
  expect_equal(food_get("a 01")$record_id, "A1")
  expect_message(se1 <- food_get("SE 1"), "socioeconomic strata")
  expect_equal(nrow(se1), 5L)
  expect_equal(nrow(food_get("SE 1", stratum = "C")), 1L)

  expect_error(food_get("Z 999"), "not found")
  expect_error(food_get(""), "empty")
  expect_error(food_data(groups = "INVALID_GROUP"), "Unknown food group")

  f_hi <- food_filter(iron >= 15, type = "food")
  expect_gt(nrow(f_hi), 0L)
  expect_true(all(f_hi$iron >= 15))

  expect_equal(nrow(food_preparations(detail = "catalog")), 567L)
  expect_equal(nrow(food_preparations(detail = "records")), 1103L)
  expect_equal(nrow(nutrient_info(category = "Minerals")), 6L)
})

test_that("Multi-basis nutrient and energy calculations are exact and preserve NA", {
  # Independent hand calculation for 60 g of A 1 (Kiwicha):
  # energy_kcal = 351 * 0.6 = 210.6; protein = 12.8 * 0.6 = 7.68; iron = 7.32 * 0.6 = 4.392; sodium = NA
  c60 <- food_calculate("A 1", grams = 60)
  expect_equal(c60$energy_kcal, 210.6)
  expect_equal(c60$protein, 7.68)
  expect_equal(c60$iron, 4.392)
  expect_true(is.na(c60$sodium))

  # Zero grams returns 0 for reported nutrients and NA for unreported nutrients
  c0 <- food_calculate("A 1", grams = 0)
  expect_equal(c0$energy_kcal, 0)
  expect_true(is.na(c0$sodium))

  # Portion basis
  cp <- food_calculate("A 1", basis = "portion", portion_g = 50)
  expect_equal(cp$energy_kcal, 175.5)

  # Isoenergetic basis (100 kcal and 1000 kcal)
  c100k <- food_calculate("A 1", basis = "100kcal", nutrients = c("energy_kcal", "protein"))
  expect_equal(c100k$energy_kcal, 100)
  expect_equal(round(c100k$protein, 4), round(12.8 * 100 / 351, 4))

  c1000k <- food_density("A 1", per_kcal = 1000, nutrients = "iron")
  expect_equal(c1000k$iron, round(7.32 * 1000 / 351, 3))

  # Zero-energy food triggers warning and NA density on 100kcal basis
  zero_e_code <- tpca2023$record_id[!is.na(tpca2023$energy_kcal) & tpca2023$energy_kcal == 0][1L]
  if (!is.na(zero_e_code)) {
    expect_warning(zd <- food_calculate(zero_e_code, basis = "100kcal"), "zero `energy_kcal`")
    expect_true(is.na(zd$protein))
  }

  # Energy differentiation & percentage distribution
  en <- food_energy("A 3", specific_factors = c(protein = 3.82, fat = 8.37, carbohydrate = 4.16))
  expect_equal(en$reported_kcal, 358)
  expect_true("atwater_specific_kcal" %in% names(en))

  ed <- food_energy_distribution("A 1")
  expect_equal(round(ed$pct_protein + ed$pct_fat + ed$pct_carbohydrate + ed$pct_fiber, 0), 100)

  # Negative quantities and ambiguous items must fail loudly
  expect_error(food_calculate("A 1", grams = -5), "non-negative")
  expect_error(food_calculate("SE 1", grams = 100), "Ambiguous preparation code")
  expect_error(food_calculate("Cebiche de pescado", grams = 100), "Ambiguous food name")
})
