test_that("Comparison, ranking, ratio, similarity, and substitution work reliably", {
  cmp_w <- food_compare(c("A 1", "A 56"), nutrients = c("energy_kcal", "protein", "iron"))
  expect_equal(nrow(cmp_w), 2L)
  cmp_l <- food_compare(c("A 1", "A 56"), nutrients = c("protein", "iron"), format = "long")
  expect_equal(nrow(cmp_l), 4L)
  expect_error(food_compare("A 1"), "at least 2")

  top_fe <- food_top("iron", n = 5, type = "food")
  expect_equal(nrow(top_fe), 5L)
  expect_true(all(diff(top_fe$value) <= 0))

  bot_na <- food_bottom("sodium", n = 5, type = "food", exclude_zero = TRUE)
  expect_equal(nrow(bot_na), 5L)
  expect_true(all(bot_na$value > 0))
  expect_true(all(diff(bot_na$value) >= 0))

  # Ratio handles 0 denominator safely as NA
  rat <- food_ratio("potassium", "sodium", food = c("D 3", "A 2"))
  expect_true(is.na(rat$ratio[1L]))
  expect_equal(rat$ratio[2L], round(98 / 18, 4))

  # Multivariate similarity across distance metrics & standardizations
  sim_euc <- food_similar("A 56", n = 4, standardize = "zscore", metric = "euclidean")
  sim_cos <- food_similar("A 56", n = 4, standardize = "robust", metric = "cosine")
  expect_equal(nrow(sim_euc), 4L)
  expect_equal(nrow(sim_cos), 4L)
  expect_false("A56" %in% sim_euc$record_id)
  expect_match(attr(sim_euc, "methodological_note"), "clinical")

  sub_alt <- food_substitute("A 56", n = 3, same_group = TRUE, max_energy_diff_pct = 20)
  expect_lte(nrow(sub_alt), 3L)
  expect_true(all(sub_alt$food_group_code == "A"))
  expect_true(all(sub_alt$energy_diff_pct <= 20))
})

test_that("Recipe calculations differentiate total, per-serving, per-100g, and warn on missing values", {
  # A 1 has NA for sodium; A 2 has sodium = 18 -> recipe must warn about partial missing nutrients!
  expect_warning(
    rec <- recipe_calculate(
      ingredients = c("A 1", "A 2"),
      grams = c(50, 150),
      servings = 2,
      final_weight_g = 250,
      recipe_name = "Mezcla kiwicha arroz"
    ),
    "unreported"
  )

  expect_s3_class(rec, "tpca_recipe")
  # Verify total energy: 50g A1 (351*0.5 = 175.5) + 150g A2 (115*1.5 = 172.5) = 348.0 kcal
  expect_equal(rec$total$energy_kcal, 348.0)
  # Per serving (2 servings): 348 / 2 = 174.0 kcal, weight = 125 g
  expect_equal(rec$per_serving$energy_kcal, 174.0)
  expect_equal(rec$per_serving$weight_g, 125.0)
  # Per 100 g of final cooked weight (250 g): 348 * (100 / 250) = 139.2 kcal
  expect_equal(rec$per_100g$energy_kcal, 139.2)

  # Ingredient contributions sum to 100%
  contrib <- recipe_contribution(rec, nutrients = "energy_kcal", value_type = "long")
  expect_equal(round(sum(contrib$pct_contribution), 1), 100.0)

  # Recalculate serving size and compare two recipes
  s4 <- recipe_serving(rec, servings = 4)
  expect_equal(s4$energy_kcal, 87.0)

  rec2 <- suppressWarnings(recipe_calculate(c("A 56", "F 29"), c(80, 80), servings = 2, recipe_name = "R2"))
  rcmp <- recipe_compare(rec, rec2, basis = "per_serving", nutrients = c("energy_kcal", "protein", "iron"))
  expect_equal(nrow(rcmp), 2L)

  # Invalid recipe arguments
  expect_error(recipe_calculate(c("A 1"), grams = -20), "positive")
  expect_error(recipe_calculate(character(0), grams = numeric(0)), "character vector")
})
