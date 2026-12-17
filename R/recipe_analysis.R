#' Calculate Nutritional Composition of a Multi-Ingredient Recipe
#'
#' @description
#' Computes the complete nutritional profile of a recipe from its edible
#' ingredient quantities, clearly differentiating between:
#' 1. **Total recipe composition** (`$total`),
#' 2. **Composition per serving** (`$per_serving`),
#' 3. **Composition per 100 g of final preparation** (`$per_100g`), and
#' 4. **Absolute and percentage contribution of each ingredient** (`$contributions`).
#'
#' Does **not** invent cooking yield or nutrient retention factors; users may
#' optionally supply `final_weight_g`, `yield_factor`, and/or `retention_factors`.
#' Missing nutrient values (`NA`) are tracked per ingredient and explicitly
#' warned rather than silently treated as complete zero contributions.
#'
#' @param ingredients Either:
#'   - A character vector of TPCA codes (`"A 1"`), `record_id` keys, or exact
#'     Spanish food names (paired with `grams`), OR
#'   - A data frame containing a food identifier column (`food`, `food_code`,
#'     `record_id`, or `food_name`), an edible quantity column (`grams`), and
#'     an optional `stratum` column.
#' @param grams Numeric vector of positive edible weights in grams (required
#'   when `ingredients` is a character vector; ignored if `ingredients` is a
#'   data frame with a `grams` column).
#' @param servings Positive numeric number of servings (default `1`).
#' @param final_weight_g Optional positive numeric final cooked weight of the
#'   preparation in grams (accounting for water evaporation or absorption). If
#'   `NULL` and `yield_factor` is `NULL`, `per_100g` uses the raw edible sum
#'   `sum(grams)` and records this assumption in `$metadata`.
#' @param yield_factor Optional positive numeric cooking weight yield factor
#'   (`final_weight = sum(grams) * yield_factor`), ignored if `final_weight_g`
#'   is provided directly.
#' @param retention_factors Optional named numeric vector of nutrient retention
#'   factors in `(0, 1]` (e.g., `c(vitamin_c = 0.70, thiamin = 0.80, folate = 0.65)`).
#'   Defaults to `1.0` (no unverified retention factor assumed).
#' @param recipe_name Character label for the recipe (default `"Custom Recipe"`).
#' @param stratum_strategy Strategy when a multi-stratum Group S code is used
#'   without an explicit stratum: `"error"` (default, requires explicit stratum)
#'   or `"mean"` (averages strata with a warning).
#'
#' @return An S3 object of class `"tpca_recipe"` containing:
#'   - `summary`: Multi-row tibble comparing `total`, `per_serving`, and
#'     `per_100g_final` side-by-side.
#'   - `total`: 1-row tibble of total recipe nutrients.
#'   - `per_serving`: 1-row tibble per serving.
#'   - `per_100g`: 1-row tibble per 100 g of final preparation.
#'   - `ingredients`: Resolved ingredient nutrient matrix.
#'   - `contributions`: Long tibble of ingredient absolute and `%` contributions.
#'   - `missing_summary`: Per-nutrient missingness audit across ingredients.
#'   - `metadata`: List of weights, yield/retention assumptions, limitations,
#'     and TPCA 2023 source attribution.
#'
#' @references
#' Reyes Garcia et al. (2023). *Tablas peruanas de composicion de alimentos*.
#' INS/MINSA/CENAN.
#'
#' @examples
#' rec <- recipe_calculate(
#'   ingredients = c("A 56", "F 29", "U 3", "B 1"),
#'   grams = c(80, 100, 150, 60),
#'   servings = 2,
#'   final_weight_g = 450,
#'   recipe_name = "Guiso andino de quinua y sangrecita"
#' )
#' rec$summary[, c("basis", "weight_g", "energy_kcal", "protein", "iron", "vitamin_c")]
#' @export
recipe_calculate <- function(ingredients,
                             grams = NULL,
                             servings = 1,
                             final_weight_g = NULL,
                             yield_factor = NULL,
                             retention_factors = NULL,
                             recipe_name = "Custom Recipe",
                             stratum_strategy = c("error", "mean")) {
  stratum_strategy <- match.arg(stratum_strategy)

  if (!is.numeric(servings) || length(servings) != 1L || is.na(servings) || servings <= 0) {
    stop("`servings` must be a single positive number.", call. = FALSE)
  }

  st_vec <- NULL
  if (is.data.frame(ingredients)) {
    id_col <- intersect(c("food", "food_code", "record_id", "food_name"), names(ingredients))
    if (length(id_col) == 0L || !("grams" %in% names(ingredients))) {
      stop("Data frame `ingredients` must include `grams` and one of `food`, `food_code`, `record_id`, `food_name`.",
           call. = FALSE)
    }
    if (nrow(ingredients) == 0L) {
      stop("`ingredients` cannot be empty.", call. = FALSE)
    }
    ing_vec <- as.character(ingredients[[id_col[1L]]])
    g_vec <- as.numeric(ingredients[["grams"]])
    if ("stratum" %in% names(ingredients)) st_vec <- as.character(ingredients[["stratum"]])
  } else {
    if (!is.character(ingredients) || length(ingredients) == 0L) {
      stop("`ingredients` must be a character vector or data frame.", call. = FALSE)
    }
    if (is.null(grams) || !is.numeric(grams) || length(grams) != length(ingredients)) {
      stop("`grams` must be a numeric vector of the same length as `ingredients`.", call. = FALSE)
    }
    ing_vec <- ingredients
    g_vec <- as.numeric(grams)
  }

  if (any(is.na(g_vec)) || any(g_vec <= 0)) {
    stop("All ingredient `grams` must be strictly positive (`> 0`) without NA.", call. = FALSE)
  }

  raw_weight <- sum(g_vec)
  if (!is.null(final_weight_g)) {
    if (!is.numeric(final_weight_g) || length(final_weight_g) != 1L || is.na(final_weight_g) || final_weight_g <= 0) {
      stop("`final_weight_g` must be a single positive number.", call. = FALSE)
    }
    fin_weight <- as.numeric(final_weight_g)
    weight_note <- "User-specified `final_weight_g` applied for per-100 g calculation."
  } else if (!is.null(yield_factor)) {
    if (!is.numeric(yield_factor) || length(yield_factor) != 1L || is.na(yield_factor) || yield_factor <= 0) {
      stop("`yield_factor` must be a single positive number.", call. = FALSE)
    }
    fin_weight <- raw_weight * as.numeric(yield_factor)
    weight_note <- sprintf("User-specified `yield_factor` (%.3f) applied to raw sum.", yield_factor)
  } else {
    fin_weight <- raw_weight
    weight_note <- "No `final_weight_g` or `yield_factor` supplied; `per_100g` assumes sum of edible ingredient weights (unadjusted for cooking moisture gain/loss)."
  }

  nut_cols <- .nut_vars()
  ret_vec <- stats::setNames(rep(1.0, length(nut_cols)), nut_cols)
  if (!is.null(retention_factors)) {
    if (!is.numeric(retention_factors) || is.null(names(retention_factors))) {
      stop("`retention_factors` must be a named numeric vector.", call. = FALSE)
    }
    .validate_nutrients(names(retention_factors), allow_null = FALSE)
    if (any(is.na(retention_factors)) || any(retention_factors <= 0) || any(retention_factors > 1.5)) {
      stop("`retention_factors` values must be positive numbers in (0, 1.5].", call. = FALSE)
    }
    ret_vec[names(retention_factors)] <- retention_factors
  }

  resolved <- .resolve_foods(
    ing_vec,
    stratum = st_vec,
    allow_multiple = FALSE,
    aggregate_strata = (stratum_strategy == "mean")
  )

  ing_tbl <- resolved[, c("record_id", "food_code", "food_name_clean", "food_group_code"), drop = FALSE]
  ing_tbl$ingredient_order <- seq_len(nrow(ing_tbl))
  ing_tbl$grams <- g_vec
  ing_tbl$weight_pct <- round(100 * g_vec / raw_weight, 2)

  for (nc in nut_cols) {
    ing_tbl[[nc]] <- resolved[[nc]] * (g_vec / 100) * ret_vec[[nc]]
  }

  # Audit missing nutrients across ingredients
  miss_rows <- lapply(nut_cols, function(nc) {
    v <- ing_tbl[[nc]]
    n_miss <- sum(is.na(v))
    wt_miss <- sum(g_vec[is.na(v)])
    tibble::tibble(
      nutrient = nc,
      n_ingredients_total = nrow(ing_tbl),
      n_ingredients_reported = sum(!is.na(v)),
      n_ingredients_missing = n_miss,
      pct_weight_covered = round(100 * (raw_weight - wt_miss) / raw_weight, 1),
      all_missing = (n_miss == nrow(ing_tbl)),
      partial_missing = (n_miss > 0L && n_miss < nrow(ing_tbl))
    )
  })
  miss_df <- dplyr::bind_rows(miss_rows)

  if (any(miss_df$partial_missing)) {
    part_n <- miss_df$nutrient[miss_df$partial_missing]
    warning(
      sprintf(
        "Recipe '%s' has unreported (`NA`) ingredient values for %d nutrient(s) (%s); totals reflect lower-bound sums of reported ingredients. Inspect `$missing_summary`.",
        recipe_name, length(part_n), paste(head(part_n, 6L), collapse = ", ")
      ),
      call. = FALSE
    )
  }

  tot_vals <- vapply(nut_cols, function(nc) {
    v <- ing_tbl[[nc]]
    if (all(is.na(v))) NA_real_ else sum(v, na.rm = TRUE)
  }, numeric(1L))

  make_row <- function(b_label, w_g, mult) {
    r <- tibble::tibble(
      recipe_name = recipe_name,
      basis = b_label,
      servings = servings,
      weight_g = round(w_g, 2)
    )
    for (nc in nut_cols) {
      r[[nc]] <- round(tot_vals[[nc]] * mult, 3)
    }
    r
  }

  tot_df  <- make_row("total_recipe", fin_weight, 1)
  serv_df <- make_row("per_serving", fin_weight / servings, 1 / servings)
  p100_df <- make_row("per_100g_final", 100, 100 / fin_weight)
  sum_df  <- dplyr::bind_rows(tot_df, serv_df, p100_df)

  # Ingredient contributions (long table)
  contrib_list <- lapply(nut_cols, function(nc) {
    v <- ing_tbl[[nc]]
    tot_nc <- tot_vals[[nc]]
    pct_v <- if (is.na(tot_nc) || tot_nc == 0) rep(NA_real_, length(v)) else round(100 * v / tot_nc, 2)
    tibble::tibble(
      recipe_name = recipe_name,
      ingredient_order = ing_tbl$ingredient_order,
      record_id = ing_tbl$record_id,
      food_code = ing_tbl$food_code,
      food_name_clean = ing_tbl$food_name_clean,
      grams = ing_tbl$grams,
      nutrient = nc,
      amount = round(v, 4),
      pct_contribution = pct_v
    )
  })
  contrib_df <- dplyr::bind_rows(contrib_list)

  res <- list(
    recipe_name = recipe_name,
    summary = sum_df,
    total = tot_df,
    per_serving = serv_df,
    per_100g = p100_df,
    ingredients = ing_tbl,
    contributions = contrib_df,
    missing_summary = miss_df,
    metadata = list(
      raw_weight_g = raw_weight,
      final_weight_g = fin_weight,
      servings = servings,
      serving_weight_g = fin_weight / servings,
      yield_note = weight_note,
      custom_retention_applied = !is.null(retention_factors),
      limitations = "Recipe sums do not account for thermal nutrient degradation or moisture changes unless explicit `final_weight_g`/`yield_factor` and `retention_factors` are provided.",
      source = .tpca_caption("en")
    )
  )
  class(res) <- c("tpca_recipe", "list")
  res
}

#' @param x A `"tpca_recipe"` object.
#' @param ... Additional arguments (currently unused).
#' @rdname recipe_calculate
#' @export
print.tpca_recipe <- function(x, ...) {
  cat(sprintf("<tpca_recipe: %s>\n", x$recipe_name))
  cat(sprintf("  Ingredients: %d | Raw weight: %.1f g | Final weight: %.1f g | Servings: %s (%.1f g/serving)\n",
              nrow(x$ingredients), x$metadata$raw_weight_g, x$metadata$final_weight_g,
              format(x$metadata$servings), x$metadata$serving_weight_g))
  cat("  Key nutrients (Total / Per serving / Per 100 g final):\n")
  cols <- intersect(c("basis", "weight_g", "energy_kcal", "protein", "fat",
                      "carbohydrate_total", "fiber", "iron", "calcium"), names(x$summary))
  base::print(x$summary[, cols, drop = FALSE])
  cat("  ", x$metadata$source, "\n", sep = "")
  invisible(x)
}

#' Extract or Recalculate Per-Serving Recipe Composition
#'
#' @description
#' Returns the nutritional composition per serving from a `"tpca_recipe"` object
#' created by [recipe_calculate()], optionally updating the number of servings
#' or target serving weight in grams.
#'
#' @param recipe A `"tpca_recipe"` object from [recipe_calculate()].
#' @param servings Optional positive number of servings overriding
#'   `recipe$metadata$servings`.
#' @param serving_weight_g Optional positive serving size in grams (overrides
#'   `servings` by scaling `recipe$per_100g` by `serving_weight_g / 100`).
#'
#' @return A 1-row tibble of per-serving nutritional values.
#'
#' @examples
#' rec <- suppressWarnings(recipe_calculate(c("A 56", "F 29"), grams = c(80, 100), servings = 2))
#' recipe_serving(rec, servings = 3)[, 1:10]
#' @export
recipe_serving <- function(recipe, servings = NULL, serving_weight_g = NULL) {
  if (!inherits(recipe, "tpca_recipe")) {
    stop("`recipe` must be a 'tpca_recipe' object produced by `recipe_calculate()`.", call. = FALSE)
  }
  nut_cols <- .nut_vars()
  if (!is.null(serving_weight_g)) {
    if (!is.numeric(serving_weight_g) || length(serving_weight_g) != 1L || serving_weight_g <= 0) {
      stop("`serving_weight_g` must be a single positive number.", call. = FALSE)
    }
    out <- recipe$per_100g
    out$basis <- sprintf("custom_serving (%.1f g)", serving_weight_g)
    out$weight_g <- serving_weight_g
    out$servings <- round(recipe$metadata$final_weight_g / serving_weight_g, 2)
    for (nc in nut_cols) {
      out[[nc]] <- round(recipe$per_100g[[nc]] * (serving_weight_g / 100), 3)
    }
    return(out)
  }
  if (!is.null(servings)) {
    if (!is.numeric(servings) || length(servings) != 1L || servings <= 0) {
      stop("`servings` must be a single positive number.", call. = FALSE)
    }
    out <- recipe$total
    out$basis <- "per_serving"
    out$servings <- servings
    out$weight_g <- round(recipe$metadata$final_weight_g / servings, 2)
    for (nc in nut_cols) {
      out[[nc]] <- round(recipe$total[[nc]] / servings, 3)
    }
    return(out)
  }
  recipe$per_serving
}

#' Compare Nutritional Profiles Across Multiple Recipes
#'
#' @description
#' Compares two or more `"tpca_recipe"` objects side-by-side on a
#' `"per_serving"`, `"per_100g"`, or `"total"` basis.
#'
#' @param ... Two or more `"tpca_recipe"` objects (or a single list of
#'   `"tpca_recipe"` objects).
#' @param basis Comparison basis: `"per_serving"` (default), `"per_100g"`, or
#'   `"total"`.
#' @param nutrients Optional character vector of nutrients to include (all 22 by
#'   default).
#'
#' @return A tibble with one row per recipe on the requested basis.
#'
#' @examples
#' r1 <- suppressWarnings(recipe_calculate(c("A 56", "F 29"), c(80, 80),
#'                                         servings = 2, recipe_name = "Quinua con sangrecita"))
#' r2 <- suppressWarnings(recipe_calculate(c("A 3", "F 83"), c(80, 80),
#'                                         servings = 2, recipe_name = "Arroz con pollo"))
#' recipe_compare(r1, r2, nutrients = c("energy_kcal", "protein", "iron", "zinc"))
#' @export
recipe_compare <- function(...,
                           basis = c("per_serving", "per_100g", "total"),
                           nutrients = NULL) {
  basis <- match.arg(basis)
  nut_cols <- .validate_nutrients(nutrients, allow_null = TRUE)
  recs <- list(...)
  if (length(recs) == 1L && is.list(recs[[1L]]) && !inherits(recs[[1L]], "tpca_recipe")) {
    recs <- recs[[1L]]
  }
  if (length(recs) < 2L || !all(vapply(recs, inherits, logical(1L), "tpca_recipe"))) {
    stop("Supply at least two 'tpca_recipe' objects created by `recipe_calculate()`.", call. = FALSE)
  }

  slot_nm <- switch(basis, per_serving = "per_serving", per_100g = "per_100g", total = "total")
  rows <- lapply(seq_along(recs), function(i) {
    r <- recs[[i]][[slot_nm]]
    if (!is.null(names(recs)) && nzchar(names(recs)[i])) {
      r$recipe_name <- names(recs)[i]
    }
    r
  })
  out <- dplyr::bind_rows(rows)
  out[, c("recipe_name", "basis", "servings", "weight_g", nut_cols), drop = FALSE]
}

#' Quantify Ingredient Contributions Within a Recipe
#'
#' @description
#' Extracts the absolute or percentage contribution of each ingredient to the
#' nutritional profile of a `"tpca_recipe"` object.
#'
#' @param recipe A `"tpca_recipe"` object from [recipe_calculate()].
#' @param nutrients Optional character vector of nutrients (defaults to key
#'   macro- and micronutrients).
#' @param value_type Either `"percentage"` (default, `%` of recipe total),
#'   `"amount"` (absolute nutrient quantity contributed by the ingredient), or
#'   `"long"` (returns both `amount` and `pct_contribution` in tidy format).
#'
#' @return A tibble of ingredient contributions.
#'
#' @examples
#' rec <- suppressWarnings(recipe_calculate(c("A 56", "F 29", "U 3"), c(80, 100, 120)))
#' recipe_contribution(rec, nutrients = c("energy_kcal", "protein", "iron"))
#' @export
recipe_contribution <- function(recipe,
                                nutrients = c("energy_kcal", "protein", "fat",
                                              "carbohydrate_total", "fiber",
                                              "calcium", "iron", "zinc", "vitamin_c"),
                                value_type = c("percentage", "amount", "long")) {
  if (!inherits(recipe, "tpca_recipe")) {
    stop("`recipe` must be a 'tpca_recipe' object produced by `recipe_calculate()`.", call. = FALSE)
  }
  value_type <- match.arg(value_type)
  nut_cols <- .validate_nutrients(nutrients, allow_null = FALSE)

  sub <- recipe$contributions[recipe$contributions$nutrient %in% nut_cols, , drop = FALSE]
  if (value_type == "long") return(sub)

  val_col <- if (value_type == "percentage") "pct_contribution" else "amount"
  tidyr::pivot_wider(
    sub[, c("ingredient_order", "record_id", "food_code", "food_name_clean",
            "grams", "nutrient", val_col), drop = FALSE],
    names_from = "nutrient",
    values_from = dplyr::all_of(val_col)
  )
}
