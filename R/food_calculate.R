#' Calculate Nutritional Composition Across Edible Quantities and Energy Bases
#'
#' @description
#' Scales validated per-100 g nutrient values from [tpca2023] to any edible
#' quantity in grams, user-defined portion weight, or isoenergetic basis
#' (`100 kcal` or `1000 kcal`). Missing values (`NA`) remain `NA` and are never
#' imputed as zero.
#'
#' @param food Character vector of TPCA codes (e.g., `"A 1"`, `"F 29"`),
#'   `record_id` keys (`"SE1_A"`), exact Spanish food names, or a tibble subset
#'   of [tpca2023].
#' @param grams Numeric vector of edible weights in grams (recycled if length 1).
#'   Used when `basis = "grams"` (default `100`). Must be non-negative (`>= 0`).
#' @param basis Calculation basis: `"grams"` (default, scales by `grams / 100`),
#'   `"100g"` (fixes reference at 100 g), `"portion"` (scales by
#'   `portion_g / 100`), `"100kcal"` (nutrient density per 100 kcal reported),
#'   or `"1000kcal"` (nutrient density per 1,000 kcal reported).
#' @param portion_g Numeric portion size in grams (required when
#'   `basis = "portion"`, must be `> 0`).
#' @param nutrients Optional character vector of nutrient names to return (all
#'   22 components by default).
#' @param stratum Optional socioeconomic stratum (`"A"`--`"E"`) for Group S
#'   preparations.
#' @param aggregate_strata Logical; if `TRUE`, averages across available strata
#'   when a multi-stratum Group S preparation code is supplied without `stratum`.
#'
#' @return A tibble containing food identifiers, `basis`, `reference_amount`,
#'   `scaling_factor`, and scaled nutrient columns.
#'
#' @details
#' Scaling formula for nutrient \eqn{X_{100}} (published per 100 g edible portion):
#' - Weight basis (`"grams"`, `"100g"`, `"portion"`):
#'   \eqn{X_w = X_{100} \times (w / 100)}, where \eqn{w} is edible weight in g.
#' - Isoenergetic basis (`"100kcal"`, `"1000kcal"`):
#'   \eqn{X_E = X_{100} \times (E_{\mathrm{ref}} / \mathrm{energy\_kcal})}.
#'   If `energy_kcal` is `0` or `NA`, isoenergetic values return `NA_real_` with
#'   a warning.
#'
#' @references
#' Reyes Garcia et al. (2023). *Tablas peruanas de composicion de alimentos*.
#' INS/MINSA/CENAN.
#'
#' @examples
#' food_calculate("A 1", grams = 60)[, c("food_code", "food_name_clean", "reference_amount",
#'                                       "energy_kcal", "protein", "iron")]
#' food_calculate(c("A 56", "F 29"), basis = "100kcal", nutrients = c("protein", "iron", "zinc"))
#' @export
food_calculate <- function(food,
                           grams = 100,
                           basis = c("grams", "100g", "portion", "100kcal", "1000kcal"),
                           portion_g = NULL,
                           nutrients = NULL,
                           stratum = NULL,
                           aggregate_strata = FALSE) {
  basis <- match.arg(basis)
  nut_cols <- .validate_nutrients(nutrients, allow_null = TRUE)
  df <- .resolve_foods(food, stratum = stratum, allow_multiple = FALSE,
                       aggregate_strata = aggregate_strata)
  n_rows <- nrow(df)

  if (basis == "grams") {
    if (!is.numeric(grams) || any(is.na(grams)) || any(grams < 0)) {
      stop("`grams` must be a non-negative numeric vector without NA.", call. = FALSE)
    }
    if (!(length(grams) %in% c(1L, n_rows))) {
      stop(sprintf("`grams` must have length 1 or match the number of foods (%d).", n_rows),
           call. = FALSE)
    }
    ref_amt <- rep_len(as.numeric(grams), n_rows)
    factor_vec <- ref_amt / 100
    basis_label <- paste0(ref_amt, " g")
  } else if (basis == "100g") {
    ref_amt <- rep(100, n_rows)
    factor_vec <- rep(1, n_rows)
    basis_label <- rep("100 g", n_rows)
  } else if (basis == "portion") {
    if (is.null(portion_g) || !is.numeric(portion_g) || any(is.na(portion_g)) || any(portion_g <= 0)) {
      stop("`portion_g` must be a positive numeric vector when `basis = \"portion\"`.", call. = FALSE)
    }
    if (!(length(portion_g) %in% c(1L, n_rows))) {
      stop(sprintf("`portion_g` must have length 1 or match the number of foods (%d).", n_rows),
           call. = FALSE)
    }
    ref_amt <- rep_len(as.numeric(portion_g), n_rows)
    factor_vec <- ref_amt / 100
    basis_label <- paste0("portion (", ref_amt, " g)")
  } else {
    target_kcal <- if (basis == "100kcal") 100 else 1000
    ek <- df$energy_kcal
    bad_e <- is.na(ek) | ek <= 0
    if (any(bad_e)) {
      warning(
        sprintf(
          "%d record(s) have missing or zero `energy_kcal` (%s); isoenergetic density set to NA.",
          sum(bad_e), paste(df$record_id[bad_e], collapse = ", ")
        ),
        call. = FALSE
      )
    }
    ref_amt <- rep(target_kcal, n_rows)
    factor_vec <- ifelse(bad_e, NA_real_, target_kcal / ek)
    basis_label <- rep(paste0(target_kcal, " kcal"), n_rows)
  }

  out <- df[, c("record_id", "food_code", "food_name_clean", "food_group_code",
                "food_group", "stratum"), drop = FALSE]
  out$basis <- basis_label
  out$reference_amount <- ref_amt
  out$scaling_factor <- round(factor_vec, 6)

  for (nc in nut_cols) {
    out[[nc]] <- df[[nc]] * factor_vec
  }

  attr(out, "tpca_source") <- .tpca_caption("en")
  out
}

#' Calculate and Contrast Reported vs. Factor-Estimated Food Energy
#'
#' @description
#' Computes energy contribution in kilocalories (`kcal`) and kilojoules (`kJ`)
#' for a given edible amount in grams, explicitly differentiating between:
#' 1. **Official table energy** (`reported_kcal`, `reported_kj`) published in
#'    TPCA 2023.
#' 2. **General Atwater estimated energy** (`atwater_general_kcal`,
#'    `atwater_general_kj`), following the official TPCA 2023 methodology
#'    (PDF p. 7): using `carbohydrate_available` (+ optional fermentable dietary
#'    fiber at 2 kcal/g) when dietary fiber is reported, or `carbohydrate_total`
#'    when dietary fiber is unreported.
#' 3. **Specific Atwater estimated energy** when custom conversion factors from
#'    [tpca_atwater] are supplied via `specific_factors`.
#'
#' @param food Character vector of TPCA codes, `record_id` keys, or exact names.
#' @param grams Non-negative edible weight in grams (default `100`).
#' @param include_fiber Logical; if `TRUE` (default), adds `2 kcal/g` (`8.368 kJ/g`)
#'   for dietary fiber when `carbohydrate_available` and `fiber` are both
#'   present (FAO Food and Nutrition Paper No. 77, 2005). If `FALSE`, computes
#'   `4 * protein + 9 * fat + 4 * carbohydrate_used`.
#' @param specific_factors Optional named numeric vector
#'   `c(protein = ..., fat = ..., carbohydrate = ...)` in kcal/g (see
#'   [tpca_atwater]) to compute specific Atwater energy.
#' @param stratum Optional socioeconomic stratum (`"A"`--`"E"`) for Group S.
#'
#' @return A tibble comparing reported energy (`reported_kcal`, `reported_kj`,
#'   `expected_kj_from_kcal`) with factor-estimated energy
#'   (`atwater_general_kcal`, `atwater_general_kj`, `carbohydrate_basis_used`,
#'   `diff_reported_vs_atwater_kcal`, and optional `atwater_specific_kcal`).
#'
#' @references
#' - Reyes Garcia et al. (2023). *Tablas peruanas de composicion de alimentos*, pp. 7--8.
#' - FAO (2005). *Food Energy: Methods of Analysis and Conversion Factors*.
#'   FAO Food and Nutrition Paper No. 77. Rome.
#'
#' @examples
#' food_energy(c("A 1", "A 56", "F 83"), grams = 100)
#' # Using specific Atwater factors for white polished rice (Table 4: 3.82, 8.37, 4.16)
#' food_energy("A 3", specific_factors = c(protein = 3.82, fat = 8.37, carbohydrate = 4.16))
#' @export
food_energy <- function(food,
                        grams = 100,
                        include_fiber = TRUE,
                        specific_factors = NULL,
                        stratum = NULL) {
  if (!is.numeric(grams) || any(is.na(grams)) || any(grams < 0)) {
    stop("`grams` must be a non-negative numeric vector without NA.", call. = FALSE)
  }
  df <- .resolve_foods(food, stratum = stratum)
  n_rows <- nrow(df)
  if (!(length(grams) %in% c(1L, n_rows))) {
    stop("`grams` must have length 1 or match the number of foods.", call. = FALSE)
  }
  w_fac <- rep_len(as.numeric(grams), n_rows) / 100

  has_fib_avail <- !is.na(df$fiber) & !is.na(df$carbohydrate_available)
  cho_val <- ifelse(has_fib_avail, df$carbohydrate_available, df$carbohydrate_total)
  cho_basis <- ifelse(has_fib_avail, "available_cho", "total_cho_no_fiber_reported")
  fib_kcal_100 <- if (isTRUE(include_fiber)) ifelse(has_fib_avail, 2 * df$fiber, 0) else 0

  atw_gen_100 <- 4 * df$protein + 9 * df$fat + 4 * cho_val + fib_kcal_100

  out <- tibble::tibble(
    record_id = df$record_id,
    food_code = df$food_code,
    food_name_clean = df$food_name_clean,
    grams = rep_len(as.numeric(grams), n_rows),
    reported_kcal = df$energy_kcal * w_fac,
    reported_kj = df$energy_kj * w_fac,
    expected_kj_from_kcal = round(df$energy_kcal * 4.184, 1) * w_fac,
    atwater_general_kcal = round(atw_gen_100 * w_fac, 1),
    atwater_general_kj = round(atw_gen_100 * 4.184 * w_fac, 1),
    carbohydrate_basis_used = cho_basis,
    diff_reported_vs_atwater_kcal = round((df$energy_kcal - atw_gen_100) * w_fac, 1)
  )

  if (!is.null(specific_factors)) {
    req_nm <- c("protein", "fat", "carbohydrate")
    if (!is.numeric(specific_factors) || !all(req_nm %in% names(specific_factors))) {
      stop("`specific_factors` must be a named numeric vector with names 'protein', 'fat', 'carbohydrate'.",
           call. = FALSE)
    }
    sp_100 <- specific_factors[["protein"]] * df$protein +
      specific_factors[["fat"]] * df$fat +
      specific_factors[["carbohydrate"]] * df$carbohydrate_total
    out$atwater_specific_kcal <- round(sp_100 * w_fac, 1)
    out$atwater_specific_kj <- round(sp_100 * 4.184 * w_fac, 1)
  }

  out
}

#' Extract Macronutrient and Proximate Composition
#'
#' @description
#' Retrieves energy and the 7 macronutrient/proximate components (`water`,
#' `protein`, `fat`, `carbohydrate_total`, `carbohydrate_available`, `fiber`,
#' `ash`) scaled to any weight, portion, or isoenergetic basis.
#'
#' @inheritParams food_calculate
#' @return A tibble with identifiers, basis metadata, `energy_kcal`, and the 7
#'   macronutrient/proximate columns.
#'
#' @examples
#' food_macros(c("A 1", "T 1", "U 3"), grams = 150)
#' @export
food_macros <- function(food,
                        grams = 100,
                        basis = c("grams", "100g", "portion", "100kcal", "1000kcal"),
                        portion_g = NULL,
                        stratum = NULL) {
  food_calculate(
    food = food,
    grams = grams,
    basis = basis,
    portion_g = portion_g,
    nutrients = c("energy_kcal", .macro_vars()),
    stratum = stratum
  )
}

#' Extract Micronutrient Composition (Minerals and Vitamins)
#'
#' @description
#' Retrieves the 6 minerals (`calcium`, `phosphorus`, `zinc`, `iron`, `sodium`,
#' `potassium`) and/or 7 vitamins (`carotene_equivalents`, `vitamin_a`,
#' `thiamin`, `riboflavin`, `niacin`, `vitamin_c`, `folate`) scaled to any
#' weight, portion, or isoenergetic basis.
#'
#' @inheritParams food_calculate
#' @param type Micronutrient subset: `"all"` (default, 13 micronutrients),
#'   `"minerals"` (6 minerals), or `"vitamins"` (7 vitamins).
#'
#' @return A tibble with identifiers, basis metadata, and requested
#'   micronutrient columns.
#'
#' @examples
#' food_micros(c("F 29", "A 1", "C 5"), type = "minerals")
#' food_micros("C 5", grams = 80, type = "vitamins")
#' @export
food_micros <- function(food,
                        grams = 100,
                        basis = c("grams", "100g", "portion", "100kcal", "1000kcal"),
                        portion_g = NULL,
                        type = c("all", "minerals", "vitamins"),
                        stratum = NULL) {
  type <- match.arg(type)
  nuts <- switch(
    type,
    all = c(.mineral_vars(), .vitamin_vars()),
    minerals = .mineral_vars(),
    vitamins = .vitamin_vars()
  )
  food_calculate(
    food = food,
    grams = grams,
    basis = basis,
    portion_g = portion_g,
    nutrients = nuts,
    stratum = stratum
  )
}

#' Calculate Isoenergetic Nutrient Density
#'
#' @description
#' Computes nutrient density expressed per `per_kcal` kilocalories (typically
#' `100` or `1000` kcal) from published `energy_kcal` and nutrient profiles:
#' \eqn{D_X = (X_{100} / \mathrm{energy\_kcal}) \times E_{\mathrm{ref}}}.
#'
#' @param food Character vector of TPCA codes, `record_id` keys, exact names, or
#'   a TPCA tibble.
#' @param per_kcal Positive reference energy in kilocalories (default `100`;
#'   commonly `100` or `1000`).
#' @param nutrients Optional character vector of nutrients (defaults to all 20
#'   non-energy nutrients).
#' @param stratum Optional socioeconomic stratum (`"A"`--`"E"`) for Group S.
#'
#' @return A tibble with identifiers, `reported_energy_kcal`, `per_kcal`, and
#'   nutrient densities per `per_kcal` kilocalories.
#'
#' @examples
#' food_density(c("A 1", "F 29", "B 1"), per_kcal = 100,
#'              nutrients = c("protein", "iron", "calcium", "vitamin_c"))
#' @export
food_density <- function(food,
                         per_kcal = 100,
                         nutrients = NULL,
                         stratum = NULL) {
  if (!is.numeric(per_kcal) || length(per_kcal) != 1L || is.na(per_kcal) || per_kcal <= 0) {
    stop("`per_kcal` must be a single positive number (e.g. 100 or 1000).", call. = FALSE)
  }
  default_nuts <- setdiff(.nut_vars(), c("energy_kcal", "energy_kj"))
  nut_cols <- if (is.null(nutrients)) default_nuts else .validate_nutrients(nutrients, allow_null = FALSE)

  df <- .resolve_foods(food, stratum = stratum)
  ek <- df$energy_kcal
  bad <- is.na(ek) | ek <= 0
  if (any(bad)) {
    warning(
      sprintf("%d record(s) have zero or missing `energy_kcal`; nutrient density is NA.", sum(bad)),
      call. = FALSE
    )
  }
  fac <- ifelse(bad, NA_real_, per_kcal / ek)

  out <- df[, c("record_id", "food_code", "food_name_clean", "food_group_code"), drop = FALSE]
  out$reported_energy_kcal <- ek
  out$per_kcal <- per_kcal
  for (nc in nut_cols) {
    out[[nc]] <- round(df[[nc]] * fac, 3)
  }
  out
}

#' Percentage Macronutrient Energy Distribution
#'
#' @description
#' Computes the percentage contribution of protein, fat, carbohydrates, and
#' (optionally) dietary fiber to macronutrient-derived energy (using general
#' Atwater factors 4--9--4--[2] kcal/g), while also reporting the ratio of
#' Atwater macronutrient energy to official published `energy_kcal`.
#'
#' @param food Character vector of TPCA codes, `record_id` keys, exact names, or
#'   a TPCA tibble.
#' @param use_available_cho Logical; if `TRUE` (default), uses
#'   `carbohydrate_available` whenever available (falling back to
#'   `carbohydrate_total` when `carbohydrate_available` is `NA`, matching TPCA
#'   2023 p. 7).
#' @param include_fiber Logical; if `TRUE` (default), attributes `2 kcal/g` to
#'   `fiber` when available carbohydrates and fiber are both reported.
#' @param stratum Optional socioeconomic stratum (`"A"`--`"E"`) for Group S.
#'
#' @return A tibble with `reported_energy_kcal`, `atwater_energy_kcal`,
#'   `protein_kcal`, `fat_kcal`, `carbohydrate_kcal`, `fiber_kcal`,
#'   `pct_protein`, `pct_fat`, `pct_carbohydrate`, `pct_fiber`, and
#'   `carbohydrate_basis`.
#'
#' @details
#' Percentages (`pct_protein`, `pct_fat`, `pct_carbohydrate`, `pct_fiber`) are
#' normalized to sum to 100% of macronutrient-derived Atwater energy so they
#' never exceed 100% when food-specific Atwater factors differ from 4--9--4.
#'
#' @examples
#' food_energy_distribution(c("A 1", "D 7", "E 32", "T 2"))
#' @export
food_energy_distribution <- function(food,
                                     use_available_cho = TRUE,
                                     include_fiber = TRUE,
                                     stratum = NULL) {
  df <- .resolve_foods(food, stratum = stratum)

  use_av <- isTRUE(use_available_cho) & !is.na(df$carbohydrate_available)
  cho_g <- ifelse(use_av, df$carbohydrate_available, df$carbohydrate_total)
  cho_basis <- ifelse(use_av, "available", "total")

  prot_k <- 4 * df$protein
  fat_k  <- 9 * df$fat
  cho_k  <- 4 * cho_g
  fib_k  <- if (isTRUE(include_fiber)) ifelse(use_av & !is.na(df$fiber), 2 * df$fiber, 0) else rep(0, nrow(df))

  tot_k <- prot_k + fat_k + cho_k + fib_k
  denom <- ifelse(is.na(tot_k) | tot_k <= 0, NA_real_, tot_k)

  tibble::tibble(
    record_id = df$record_id,
    food_code = df$food_code,
    food_name_clean = df$food_name_clean,
    reported_energy_kcal = df$energy_kcal,
    atwater_energy_kcal = round(tot_k, 1),
    protein_kcal = round(prot_k, 1),
    fat_kcal = round(fat_k, 1),
    carbohydrate_kcal = round(cho_k, 1),
    fiber_kcal = round(fib_k, 1),
    pct_protein = round(100 * prot_k / denom, 1),
    pct_fat = round(100 * fat_k / denom, 1),
    pct_carbohydrate = round(100 * cho_k / denom, 1),
    pct_fiber = round(100 * fib_k / denom, 1),
    carbohydrate_basis = cho_basis
  )
}
