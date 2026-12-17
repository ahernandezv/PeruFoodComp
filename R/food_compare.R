#' Compare Nutritional Profiles Across Peruvian Foods
#'
#' @description
#' Compares two or more foods or preparations side-by-side on a weight (`100g`,
#' `grams`) or isoenergetic (`100kcal`, `1000kcal`) basis, returning either a
#' wide comparison table or a tidy long table with units.
#'
#' @param foods Character vector of at least 2 TPCA codes, `record_id` keys, or
#'   exact Spanish food names (or a TPCA tibble).
#' @param nutrients Optional character vector of nutrients to compare (defaults
#'   to key macro- and micronutrients when `NULL`).
#' @param basis Comparison basis: `"100g"` (default), `"grams"`, `"100kcal"`, or
#'   `"1000kcal"`.
#' @param grams Edible quantity in grams when `basis = "grams"` (default `100`).
#' @param format Output layout: `"wide"` (default, one row per food) or `"long"`
#'   (tidy format with `nutrient`, `spanish_name`, `unit`, and `value`).
#' @param stratum Optional socioeconomic stratum (`"A"`--`"E"`) for Group S.
#'
#' @return A tibble comparing the selected foods.
#'
#' @examples
#' food_compare(c("A 1", "A 56", "A 3"), nutrients = c("energy_kcal", "protein", "fiber", "iron"))
#' food_compare(c("F 29", "F 83"), basis = "100kcal",
#'              nutrients = c("protein", "iron", "zinc"), format = "long")
#' @export
food_compare <- function(foods,
                         nutrients = NULL,
                         basis = c("100g", "grams", "100kcal", "1000kcal"),
                         grams = 100,
                         format = c("wide", "long"),
                         stratum = NULL) {
  basis <- match.arg(basis)
  format <- match.arg(format)
  if (!is.data.frame(foods) && length(foods) < 2L) {
    stop("`foods` must contain at least 2 items to compare.", call. = FALSE)
  }
  nut_cols <- if (is.null(nutrients)) {
    c("energy_kcal", "protein", "fat", "carbohydrate_total", "fiber",
      "calcium", "iron", "zinc", "sodium", "potassium", "vitamin_a", "vitamin_c")
  } else {
    .validate_nutrients(nutrients, allow_null = FALSE)
  }

  calc <- food_calculate(
    food = foods,
    grams = grams,
    basis = basis,
    nutrients = nut_cols,
    stratum = stratum
  )

  if (format == "wide") return(calc)

  comp <- PeruFoodComp::tpca_components
  long_df <- tidyr::pivot_longer(
    calc,
    cols = dplyr::all_of(nut_cols),
    names_to = "nutrient",
    values_to = "value"
  )
  long_df <- dplyr::left_join(
    long_df,
    comp[, c("variable_name", "spanish_name", "english_name", "unit_display")],
    by = c("nutrient" = "variable_name")
  )
  dplyr::rename(long_df, unit = "unit_display")
}

#' Order Peruvian Foods by Nutrient Content or Nutrient Density
#'
#' @description
#' Ranks foods and/or preparations by a target nutritional component on a per-100 g
#' or isoenergetic (`100kcal`, `1000kcal`) basis, excluding records where the
#' target nutrient is unreported (`NA`).
#'
#' @param nutrient Single nutrient variable name (e.g., `"iron"`, `"protein"`,
#'   `"vitamin_c"`).
#' @param n Optional positive integer limiting the number of returned rows
#'   (`NULL` returns all ranked records).
#' @param groups Optional character vector of food group codes (`"A"`--`"U"`, `"S"`).
#' @param type Record type filter: `"food"` (default, Groups A--U), `"all"`, or
#'   `"preparation"`.
#' @param basis Ranking basis: `"100g"` (default), `"100kcal"`, or `"1000kcal"`.
#' @param decreasing Logical; `TRUE` (default) ranks highest-to-lowest, `FALSE`
#'   lowest-to-highest.
#' @param exclude_zero Logical; if `TRUE`, omits items with zero/trace (`0`)
#'   values (useful when ranking lowest non-zero sources). Default `FALSE`.
#'
#' @return A tibble with `rank`, identifiers, `basis`, `energy_kcal`, and the
#'   ranked nutrient value (`value` and original column).
#'
#' @examples
#' food_rank("iron", n = 10, type = "food")
#' food_rank("protein", n = 5, groups = "T", basis = "100kcal")
#' @export
food_rank <- function(nutrient,
                      n = NULL,
                      groups = NULL,
                      type = c("food", "all", "preparation"),
                      basis = c("100g", "100kcal", "1000kcal"),
                      decreasing = TRUE,
                      exclude_zero = FALSE) {
  type <- match.arg(type)
  basis <- match.arg(basis)
  if (!is.character(nutrient) || length(nutrient) != 1L) {
    stop("`nutrient` must be a single nutrient name.", call. = FALSE)
  }
  .validate_nutrients(nutrient, allow_null = FALSE)
  if (!is.null(n) && (!is.numeric(n) || length(n) != 1L || n < 1)) {
    stop("`n` must be a positive integer or NULL.", call. = FALSE)
  }

  df <- food_data(type = type, groups = groups)
  raw_v <- df[[nutrient]]

  if (basis == "100g") {
    metric_v <- raw_v
  } else {
    target_k <- if (basis == "100kcal") 100 else 1000
    ek <- df$energy_kcal
    metric_v <- ifelse(is.na(ek) | ek <= 0, NA_real_, raw_v * (target_k / ek))
  }

  keep <- !is.na(metric_v)
  if (isTRUE(exclude_zero)) {
    keep <- keep & (metric_v > 0)
  }
  sub <- df[keep, , drop = FALSE]
  mv <- metric_v[keep]

  ord <- order(mv, decreasing = isTRUE(decreasing), sub$record_id)
  sub <- sub[ord, , drop = FALSE]
  mv <- mv[ord]

  comp_row <- PeruFoodComp::tpca_components[PeruFoodComp::tpca_components$variable_name == nutrient, ]
  val_100g <- sub[[nutrient]]
  out <- tibble::tibble(
    rank = seq_len(nrow(sub)),
    record_id = sub$record_id,
    food_code = sub$food_code,
    food_name_clean = sub$food_name_clean,
    food_group_code = sub$food_group_code,
    food_group = sub$food_group,
    stratum = sub$stratum,
    basis = basis,
    nutrient = nutrient,
    unit = comp_row$unit_display[1L],
    value = round(mv, 3),
    value_per_100g = val_100g,
    energy_kcal_per_100g = sub$energy_kcal
  )

  if (!is.null(n) && nrow(out) > n) {
    out <- out[seq_len(as.integer(n)), , drop = FALSE]
  }
  out
}

#' Identify Peruvian Foods with the Highest Content of a Nutrient
#'
#' @description
#' Convenience wrapper around [food_rank()] returning the top `n` foods or
#' preparations with the highest content (or energy density) of `nutrient`.
#'
#' @inheritParams food_rank
#' @param n Number of top records to return (default `10`).
#' @return A ranked tibble of top nutrient sources.
#'
#' @examples
#' food_top("vitamin_c", n = 10, groups = "C")
#' food_top("calcium", n = 8, type = "food")
#' @export
food_top <- function(nutrient,
                     n = 10,
                     groups = NULL,
                     type = c("food", "all", "preparation"),
                     basis = c("100g", "100kcal", "1000kcal")) {
  food_rank(nutrient = nutrient, n = n, groups = groups, type = type,
            basis = basis, decreasing = TRUE, exclude_zero = FALSE)
}

#' Identify Peruvian Foods with the Lowest Content of a Nutrient
#'
#' @description
#' Convenience wrapper around [food_rank()] returning the bottom `n` foods or
#' preparations with the lowest content (or energy density) of `nutrient`.
#'
#' @inheritParams food_rank
#' @param n Number of lowest records to return (default `10`).
#' @return A ranked tibble of lowest-content records.
#'
#' @examples
#' food_bottom("sodium", n = 10, groups = "F", exclude_zero = TRUE)
#' @export
food_bottom <- function(nutrient,
                        n = 10,
                        groups = NULL,
                        type = c("food", "all", "preparation"),
                        basis = c("100g", "100kcal", "1000kcal"),
                        exclude_zero = FALSE) {
  food_rank(nutrient = nutrient, n = n, groups = groups, type = type,
            basis = basis, decreasing = FALSE, exclude_zero = exclude_zero)
}

#' Compute Ratios Between Pairs of Nutritional Components
#'
#' @description
#' Computes nutrient-to-nutrient ratios (e.g., `potassium / sodium`,
#' `calcium / phosphorus`, `iron / energy_kcal`) for selected foods or across
#' entire food groups. Zero or missing denominators yield `NA_real_`.
#'
#' @param numerator Single nutrient name for the numerator (e.g., `"potassium"`).
#' @param denominator Single nutrient name for the denominator (e.g., `"sodium"`).
#' @param food Optional character vector of TPCA codes, `record_id` keys, or
#'   exact food names. If `NULL` (default), computes the ratio across all
#'   records matching `type` and `groups`.
#' @param groups Optional character vector of food group codes when `food = NULL`.
#' @param type Record type when `food = NULL`: `"food"` (default), `"all"`, or
#'   `"preparation"`.
#' @param top_n Optional positive integer; if supplied, orders by descending
#'   finite ratio and returns the top `top_n` rows.
#' @param stratum Optional socioeconomic stratum (`"A"`--`"E"`) when `food` is supplied.
#'
#' @return A tibble containing `numerator`, `denominator`, raw per-100 g values,
#'   and `ratio`.
#'
#' @examples
#' food_ratio("calcium", "phosphorus", food = c("A 1", "A 56", "G 14"))
#' food_ratio("potassium", "sodium", groups = "U", top_n = 5)
#' @export
food_ratio <- function(numerator,
                       denominator,
                       food = NULL,
                       groups = NULL,
                       type = c("food", "all", "preparation"),
                       top_n = NULL,
                       stratum = NULL) {
  type <- match.arg(type)
  if (!is.character(numerator) || length(numerator) != 1L ||
      !is.character(denominator) || length(denominator) != 1L) {
    stop("`numerator` and `denominator` must each be a single nutrient name.", call. = FALSE)
  }
  .validate_nutrients(c(numerator, denominator), allow_null = FALSE)

  df <- if (is.null(food)) {
    food_data(type = type, groups = groups)
  } else {
    .resolve_foods(food, stratum = stratum)
  }

  num_v <- df[[numerator]]
  den_v <- df[[denominator]]
  rat <- ifelse(is.na(num_v) | is.na(den_v) | den_v == 0, NA_real_, num_v / den_v)

  out <- tibble::tibble(
    record_id = df$record_id,
    food_code = df$food_code,
    food_name_clean = df$food_name_clean,
    food_group_code = df$food_group_code,
    numerator = numerator,
    numerator_value = num_v,
    denominator = denominator,
    denominator_value = den_v,
    ratio = round(rat, 4)
  )

  if (!is.null(top_n)) {
    if (!is.numeric(top_n) || length(top_n) != 1L || top_n < 1) {
      stop("`top_n` must be a positive integer.", call. = FALSE)
    }
    out <- out[!is.na(out$ratio), , drop = FALSE]
    out <- out[order(-out$ratio, out$record_id), , drop = FALSE]
    out <- head(out, as.integer(top_n))
  }
  out
}

#' Identify Nutritionally Similar Peruvian Foods in Multivariate Space
#'
#' @description
#' Computes standardized multivariate distances between a target food and
#' candidate items in [tpca2023] across a user-selected panel of nutrients.
#'
#' @param food Single TPCA code, `record_id`, or exact Spanish food name.
#' @param nutrients Character vector of at least 2 nutrients defining the
#'   comparison profile. Defaults to a non-redundant 8-nutrient profile
#'   (`energy_kcal`, `protein`, `fat`, `carbohydrate_total`, `fiber`, `calcium`,
#'   `iron`, `zinc`).
#' @param n Number of nearest neighbors to return (default `10`).
#' @param standardize Feature scaling method applied across candidate items
#'   prior to distance calculation: `"zscore"` (default, mean 0 / SD 1),
#'   `"robust"` (median / IQR), `"minmax"` (`[0, 1]`), or `"none"`.
#' @param metric Multivariate distance metric: `"euclidean"` (default),
#'   `"manhattan"`, or `"cosine"` (`1 - cosine_similarity`).
#' @param same_group Logical; if `TRUE`, restricts candidates to the same
#'   `food_group_code` as `food`. Default `FALSE`.
#' @param type Candidate pool: `"food"` (default, Groups A--U), `"all"`, or
#'   `"preparation"`.
#' @param stratum Optional socioeconomic stratum (`"A"`--`"E"`) if `food` is in Group S.
#'
#' @return A tibble of the `n` nearest foods ordered by ascending `distance`,
#'   including `similarity_index` (`1 / (1 + distance)`), `n_nutrients_compared`,
#'   and per-100 g values of the compared nutrients.
#'
#' @details
#' **Methodological details & limitations:**
#' - Because nutrients span heterogeneous units (`kcal`, `g`, `mg`, `ug`),
#'   standardization (`"zscore"` or `"robust"`) prevents high-magnitude
#'   components (e.g., `energy_kcal`, `potassium`, `calcium`) from dominating
#'   trace micronutrients (`iron`, `zinc`, `thiamin`).
#' - Only nutrients that are non-missing in the target food are used; candidate
#'   records must have complete observations across those active nutrients.
#' - **Disclaimer:** Mathematical similarity in nutrient space does **not**
#'   imply clinical, dietetic, bioavailability (e.g., heme vs. non-heme iron),
#'   allergenic, or culinary equivalence.
#'
#' @examples
#' food_similar("A 1", n = 5)
#' food_similar("F 29", nutrients = c("protein", "iron", "zinc"), n = 5, same_group = TRUE)
#' @export
food_similar <- function(food,
                         nutrients = c("energy_kcal", "protein", "fat",
                                       "carbohydrate_total", "fiber",
                                       "calcium", "iron", "zinc"),
                         n = 10,
                         standardize = c("zscore", "robust", "minmax", "none"),
                         metric = c("euclidean", "manhattan", "cosine"),
                         same_group = FALSE,
                         type = c("food", "all", "preparation"),
                         stratum = NULL) {
  standardize <- match.arg(standardize)
  metric <- match.arg(metric)
  type <- match.arg(type)

  if (length(food) != 1L) {
    stop("`food` must identify a single target food.", call. = FALSE)
  }
  nut_cols <- .validate_nutrients(nutrients, allow_null = FALSE)
  if (length(nut_cols) < 2L) {
    stop("`nutrients` must include at least 2 nutritional components.", call. = FALSE)
  }
  if (!is.numeric(n) || length(n) != 1L || n < 1) {
    stop("`n` must be a positive integer.", call. = FALSE)
  }

  target_row <- .resolve_foods(food, stratum = stratum)
  avail_nuts <- nut_cols[!is.na(unlist(target_row[1L, nut_cols]))]
  if (length(avail_nuts) < 2L) {
    stop("Target food has fewer than 2 non-missing values among the requested `nutrients`.",
         call. = FALSE)
  }
  if (length(avail_nuts) < length(nut_cols)) {
    dropped <- setdiff(nut_cols, avail_nuts)
    warning(
      sprintf("Target '%s' is missing %s; computing similarity on %d available nutrients.",
              target_row$record_id[1L], paste(dropped, collapse = ", "), length(avail_nuts)),
      call. = FALSE
    )
  }

  pool <- food_data(type = type)
  # Ensure target row is inside pool for joint standardization
  if (!(target_row$record_id[1L] %in% pool$record_id)) {
    pool <- dplyr::bind_rows(target_row, pool)
  }
  if (isTRUE(same_group)) {
    pool <- pool[pool$food_group_code == target_row$food_group_code[1L], , drop = FALSE]
  }

  cc <- stats::complete.cases(pool[, avail_nuts, drop = FALSE])
  pool <- pool[cc, , drop = FALSE]
  if (nrow(pool) < 2L) {
    stop("Insufficient candidate foods with complete data across the selected nutrients.", call. = FALSE)
  }

  mat <- as.matrix(pool[, avail_nuts, drop = FALSE])
  storage.mode(mat) <- "double"

  smat <- switch(
    standardize,
    none = mat,
    zscore = {
      mu <- colMeans(mat)
      sdv <- apply(mat, 2L, stats::sd)
      sdv[sdv == 0 | is.na(sdv)] <- 1
      scale(mat, center = mu, scale = sdv)
    },
    robust = {
      med <- apply(mat, 2L, stats::median)
      iqr <- apply(mat, 2L, stats::IQR)
      iqr[iqr == 0 | is.na(iqr)] <- 1
      scale(mat, center = med, scale = iqr)
    },
    minmax = {
      mn <- apply(mat, 2L, min)
      mx <- apply(mat, 2L, max)
      rg <- mx - mn
      rg[rg == 0 | is.na(rg)] <- 1
      scale(mat, center = mn, scale = rg)
    }
  )

  t_idx <- which(pool$record_id == target_row$record_id[1L])[1L]
  t_vec <- smat[t_idx, ]

  dists <- switch(
    metric,
    euclidean = sqrt(colSums((t(smat) - t_vec)^2)),
    manhattan = colSums(abs(t(smat) - t_vec)),
    cosine = {
      t_norm <- sqrt(sum(t_vec^2))
      r_norms <- sqrt(rowSums(smat^2))
      denom <- t_norm * r_norms
      cos_sim <- ifelse(denom == 0, 0, as.numeric(smat %*% t_vec) / denom)
      pmax(0, 1 - cos_sim)
    }
  )

  cand <- pool[-t_idx, , drop = FALSE]
  cand_d <- dists[-t_idx]
  ord <- order(cand_d, cand$record_id)
  cand <- cand[ord, , drop = FALSE]
  cand_d <- cand_d[ord]

  keep_n <- min(as.integer(n), nrow(cand))
  cand <- cand[seq_len(keep_n), , drop = FALSE]
  cand_d <- cand_d[seq_len(keep_n)]

  out <- tibble::tibble(
    rank = seq_len(keep_n),
    target_record_id = target_row$record_id[1L],
    record_id = cand$record_id,
    food_code = cand$food_code,
    food_name_clean = cand$food_name_clean,
    food_group_code = cand$food_group_code,
    food_group = cand$food_group,
    distance = round(cand_d, 4),
    similarity_index = round(1 / (1 + cand_d), 4),
    metric = metric,
    standardization = standardize,
    n_nutrients_compared = length(avail_nuts)
  )
  for (an in avail_nuts) {
    out[[an]] <- cand[[an]]
  }

  attr(out, "methodological_note") <- paste(
    "Multivariate nutritional similarity reflects mathematical proximity in standardized nutrient space;",
    "it does NOT establish clinical, dietetic, allergenic, or bioavailability equivalence."
  )
  out
}

#' Propose Candidate Nutritional Alternatives by Multivariate Profile Similarity
#'
#' @description
#' Identifies candidate food alternatives with similar multivariate nutrient
#' profiles within an optional food-group and caloric-tolerance window.
#'
#' @inheritParams food_similar
#' @param n Number of candidate alternatives to return (default `5`).
#' @param same_group Logical; defaults to `TRUE` so proposed alternatives belong
#'   to the same culinary/botanical TPCA food group unless overridden.
#' @param max_energy_diff_pct Optional positive percentage (default `35`);
#'   restricts candidates to within `+/- max_energy_diff_pct`% of the target
#'   food's `energy_kcal` (`NULL` disables the caloric window).
#'
#' @return A tibble of candidate alternatives ordered by ascending standardized
#'   distance, with `energy_diff_pct` and an explicit non-clinical-equivalence
#'   note column `dietetic_disclaimer`.
#'
#' @details
#' **Important limitation:** Proposed alternatives represent exploratory
#' compositional proximity per 100 g in TPCA 2023 and must **not** be
#' interpreted as clinical, therapeutic, allergenic, or culinary substitutes
#' without professional nutritional judgment.
#'
#' @examples
#' food_substitute("A 56", n = 5)
#' @export
food_substitute <- function(food,
                            nutrients = c("energy_kcal", "protein", "fat",
                                          "carbohydrate_total", "iron", "calcium"),
                            n = 5,
                            same_group = TRUE,
                            max_energy_diff_pct = 35,
                            standardize = c("zscore", "robust", "minmax", "none"),
                            metric = c("euclidean", "manhattan", "cosine"),
                            stratum = NULL) {
  standardize <- match.arg(standardize)
  metric <- match.arg(metric)

  target_row <- .resolve_foods(food, stratum = stratum)
  sim <- food_similar(
    food = target_row$record_id[1L],
    nutrients = unique(c("energy_kcal", nutrients)),
    n = 500L,
    standardize = standardize,
    metric = metric,
    same_group = same_group,
    type = target_row$record_type[1L]
  )

  t_ek <- target_row$energy_kcal[1L]
  if (!is.null(max_energy_diff_pct) && !is.na(t_ek) && t_ek > 0) {
    if (!is.numeric(max_energy_diff_pct) || length(max_energy_diff_pct) != 1L || max_energy_diff_pct <= 0) {
      stop("`max_energy_diff_pct` must be a positive number or NULL.", call. = FALSE)
    }
    ediff <- 100 * abs(sim$energy_kcal - t_ek) / t_ek
    sim$energy_diff_pct <- round(ediff, 1)
    sim <- sim[!is.na(ediff) & ediff <= max_energy_diff_pct, , drop = FALSE]
  } else {
    sim$energy_diff_pct <- NA_real_
  }

  sim <- head(sim, as.integer(n))
  if (nrow(sim) > 0L) {
    sim$rank <- seq_len(nrow(sim))
    sim$dietetic_disclaimer <- "Exploratory compositional similarity only; not clinical or dietetic equivalence."
  }
  sim
}
