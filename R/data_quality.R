#' Validate Nutritional Internal Consistency of Food Composition Data
#'
#' @description
#' Executes transparent, reproducible internal consistency checks on [tpca2023]
#' (or a custom subset):
#' 1. Negative values in any nutritional component.
#' 2. Individual proximate components (`water`, `protein`, `fat`,
#'    `carbohydrate_total`, `fiber`, `ash`) exceeding `100 g/100 g`.
#' 3. Proximate mass-balance sum deviating from `100 g` by more than `prox_tol` g.
#' 4. Available carbohydrates exceeding total carbohydrates (`> 0.05 g`).
#' 5. Carbohydrate mass-balance difference `|avail - (total - fiber)| > carb_tol`.
#' 6. Energy unit conversion discrepancy `|energy_kj - round(energy_kcal * 4.184)| > energy_kj_tol`.
#'
#' @param data Optional food composition tibble (defaults to [tpca2023]).
#' @param prox_tol Tolerance in grams around `100 g` for proximate sum check
#'   (default `5`).
#' @param energy_kj_tol Tolerance in kJ for `kcal * 4.184` check (default `2`).
#' @param carb_tol Tolerance in grams for `total - fiber` vs. `available` check
#'   (default `0.2`).
#'
#' @return A list with `$summary` (counts by validation rule) and `$issues`
#'   (record-level flagged anomalies with `record_id`, `food_code`, `pdf_page`,
#'   `rule`, and `detail`).
#'
#' @examples
#' val <- data_validate()
#' val$summary
#' @export
data_validate <- function(data = NULL,
                          prox_tol = 5,
                          energy_kj_tol = 2,
                          carb_tol = 0.2) {
  df <- if (is.null(data)) PeruFoodComp::tpca2023 else data
  if (!is.data.frame(df) || nrow(df) == 0L) {
    stop("`data` must be a non-empty TPCA data frame.", call. = FALSE)
  }

  nut_cols <- intersect(.nut_vars(), names(df))
  issues <- list()

  # 1. Negative values
  for (nc in nut_cols) {
    idx <- which(!is.na(df[[nc]]) & df[[nc]] < 0)
    if (length(idx) > 0L) {
      issues[[length(issues) + 1L]] <- tibble::tibble(
        record_id = df$record_id[idx], food_code = df$food_code[idx],
        food_name_clean = df$food_name_clean[idx], pdf_page = df$pdf_page[idx],
        rule = "negative_value",
        detail = sprintf("%s = %g", nc, df[[nc]][idx])
      )
    }
  }

  # 2. Single proximate > 100 g
  for (nc in intersect(.macro_vars(), names(df))) {
    idx <- which(!is.na(df[[nc]]) & df[[nc]] > 100)
    if (length(idx) > 0L) {
      issues[[length(issues) + 1L]] <- tibble::tibble(
        record_id = df$record_id[idx], food_code = df$food_code[idx],
        food_name_clean = df$food_name_clean[idx], pdf_page = df$pdf_page[idx],
        rule = "proximate_gt_100g",
        detail = sprintf("%s = %g g/100 g", nc, df[[nc]][idx])
      )
    }
  }

  # 3. Proximate mass balance
  p5 <- c("water", "protein", "fat", "carbohydrate_total", "ash")
  if (all(p5 %in% names(df))) {
    cc <- stats::complete.cases(df[, p5, drop = FALSE])
    psum <- round(df$water + df$protein + df$fat + df$carbohydrate_total + df$ash, 1)
    idx_p <- which(cc & abs(psum - 100) > prox_tol)
    if (length(idx_p) > 0L) {
      issues[[length(issues) + 1L]] <- tibble::tibble(
        record_id = df$record_id[idx_p], food_code = df$food_code[idx_p],
        food_name_clean = df$food_name_clean[idx_p], pdf_page = df$pdf_page[idx_p],
        rule = "proximate_sum_deviation",
        detail = sprintf("sum = %.1f g (diff = %+.1f g)", psum[idx_p], psum[idx_p] - 100)
      )
    }
  }

  # 4. Available CHO > Total CHO
  if (all(c("carbohydrate_total", "carbohydrate_available") %in% names(df))) {
    idx_c1 <- which(!is.na(df$carbohydrate_total) & !is.na(df$carbohydrate_available) &
                      (df$carbohydrate_available - df$carbohydrate_total > 0.05))
    if (length(idx_c1) > 0L) {
      issues[[length(issues) + 1L]] <- tibble::tibble(
        record_id = df$record_id[idx_c1], food_code = df$food_code[idx_c1],
        food_name_clean = df$food_name_clean[idx_c1], pdf_page = df$pdf_page[idx_c1],
        rule = "available_cho_exceeds_total",
        detail = sprintf("avail = %.1f > total = %.1f g",
                         df$carbohydrate_available[idx_c1], df$carbohydrate_total[idx_c1])
      )
    }
  }

  # 5. Carbohydrate balance (total - fiber vs available)
  if (all(c("carbohydrate_total", "carbohydrate_available", "fiber") %in% names(df))) {
    cdiff <- round(df$carbohydrate_available - (df$carbohydrate_total - df$fiber), 1)
    idx_c2 <- which(!is.na(cdiff) & abs(cdiff) > carb_tol)
    if (length(idx_c2) > 0L) {
      issues[[length(issues) + 1L]] <- tibble::tibble(
        record_id = df$record_id[idx_c2], food_code = df$food_code[idx_c2],
        food_name_clean = df$food_name_clean[idx_c2], pdf_page = df$pdf_page[idx_c2],
        rule = "carbohydrate_balance_deviation",
        detail = sprintf("total=%.1f, avail=%.1f, fiber=%.1f (diff=%+.1f g)",
                         df$carbohydrate_total[idx_c2], df$carbohydrate_available[idx_c2],
                         df$fiber[idx_c2], cdiff[idx_c2])
      )
    }
  }

  # 6. Energy kcal vs kJ
  if (all(c("energy_kcal", "energy_kj") %in% names(df))) {
    ediff <- df$energy_kj - round(df$energy_kcal * 4.184)
    idx_e <- which(!is.na(ediff) & abs(ediff) > energy_kj_tol)
    if (length(idx_e) > 0L) {
      issues[[length(issues) + 1L]] <- tibble::tibble(
        record_id = df$record_id[idx_e], food_code = df$food_code[idx_e],
        food_name_clean = df$food_name_clean[idx_e], pdf_page = df$pdf_page[idx_e],
        rule = "energy_kcal_kj_deviation",
        detail = sprintf("%g kcal vs %g kJ (expected %g kJ; diff=%+g kJ)",
                         df$energy_kcal[idx_e], df$energy_kj[idx_e],
                         round(df$energy_kcal[idx_e] * 4.184), ediff[idx_e])
      )
    }
  }

  iss_df <- if (length(issues) == 0L) {
    tibble::tibble(record_id = character(0), food_code = character(0),
                   food_name_clean = character(0), pdf_page = integer(0),
                   rule = character(0), detail = character(0))
  } else {
    dplyr::bind_rows(issues)
  }

  all_rules <- c(
    "negative_value", "proximate_gt_100g", "proximate_sum_deviation",
    "available_cho_exceeds_total", "carbohydrate_balance_deviation",
    "energy_kcal_kj_deviation"
  )
  sum_tbl <- tibble::tibble(
    rule = all_rules,
    n_flagged = vapply(all_rules, function(r) sum(iss_df$rule == r), integer(1L), USE.NAMES = FALSE),
    n_evaluated_records = nrow(df)
  )

  list(summary = sum_tbl, issues = iss_df)
}

#' Summarize Missing (`NA`) and Zero/Trace (`0`) Values Across Nutrients
#'
#' @description
#' Quantifies unreported values (`NA`, printed as bullet in TPCA 2023) alongside
#' zero/trace determinations (`0`, `0.0`, `0.00`) per nutritional component and
#' optionally per food group.
#'
#' @param data Optional food composition tibble (defaults to [tpca2023]).
#' @param by_group Logical; stratify by `food_group_code` if `TRUE` (default `FALSE`).
#' @param type Record subset when `data = NULL`: `"all"` (default), `"food"`, or
#'   `"preparation"`.
#'
#' @return A tibble with `n_total`, `n_reported`, `n_missing`, `pct_missing`,
#'   `pct_completeness`, `n_zero_or_trace`, and `pct_zero_or_trace`.
#'
#' @examples
#' head(data_missing(type = "food"))
#' @export
data_missing <- function(data = NULL,
                         by_group = FALSE,
                         type = c("all", "food", "preparation")) {
  type <- match.arg(type)
  df <- if (is.null(data)) food_data(type = type) else data
  nut_cols <- intersect(.nut_vars(), names(df))

  splits <- if (isTRUE(by_group)) split(df, df$food_group_code) else list(ALL = df)
  rows <- list()
  for (g_nm in names(splits)) {
    sub <- splits[[g_nm]]
    ntot <- nrow(sub)
    for (nc in nut_cols) {
      v <- sub[[nc]]
      nmis <- sum(is.na(v))
      nrep <- ntot - nmis
      nzer <- sum(!is.na(v) & v == 0)
      base_r <- if (isTRUE(by_group)) {
        tibble::tibble(food_group_code = sub$food_group_code[1L],
                       food_group = sub$food_group[1L],
                       nutrient = nc)
      } else {
        tibble::tibble(nutrient = nc)
      }
      rows[[length(rows) + 1L]] <- dplyr::bind_cols(
        base_r,
        tibble::tibble(
          n_total = ntot,
          n_reported = nrep,
          n_missing = nmis,
          pct_missing = round(100 * nmis / pmax(ntot, 1L), 2),
          pct_completeness = round(100 * nrep / pmax(ntot, 1L), 2),
          n_zero_or_trace = nzer,
          pct_zero_or_trace = round(100 * nzer / pmax(ntot, 1L), 2)
        )
      )
    }
  }
  dplyr::bind_rows(rows)
}

#' Evaluate Analytical Completeness Coverage of TPCA 2023
#'
#' @description
#' Computes nutritional data coverage summarized by `"nutrient"`, `"group"`,
#' `"record_type"`, or `"data_origin"`.
#'
#' @param data Optional food composition tibble (defaults to [tpca2023]).
#' @param by Grouping dimension: `"nutrient"` (default), `"group"`,
#'   `"record_type"`, or `"data_origin"`.
#'
#' @return A tibble of completeness metrics.
#'
#' @examples
#' data_coverage(by = "group")
#' data_coverage(by = "record_type")
#' @export
data_coverage <- function(data = NULL,
                          by = c("nutrient", "group", "record_type", "data_origin")) {
  by <- match.arg(by)
  df <- if (is.null(data)) PeruFoodComp::tpca2023 else data
  nut_cols <- intersect(.nut_vars(), names(df))

  if (by == "nutrient") {
    return(data_missing(data = df, by_group = FALSE))
  }

  grp_col <- switch(
    by,
    group = c("food_group_code", "food_group"),
    record_type = "record_type",
    data_origin = "data_origin"
  )

  mat_non_na <- !is.na(as.matrix(df[, nut_cols, drop = FALSE]))
  df$.n_rep <- rowSums(mat_non_na)
  df$.n_pos <- ncol(mat_non_na)

  df %>%
    dplyr::group_by(dplyr::across(dplyr::all_of(grp_col))) %>%
    dplyr::summarise(
      n_records = dplyr::n(),
      n_unique_codes = dplyr::n_distinct(.data$food_code),
      total_cells = sum(.data$.n_pos),
      reported_cells = sum(.data$.n_rep),
      mean_nutrients_per_record = round(mean(.data$.n_rep), 2),
      pct_coverage = round(100 * sum(.data$.n_rep) / pmax(sum(.data$.n_pos), 1L), 2),
      .groups = "drop"
    ) %>%
    dplyr::arrange(dplyr::desc(.data$pct_coverage))
}

#' Detect Duplicate Codes, Shared Food Names, or Identical Nutrient Profiles
#'
#' @description
#' Screens [tpca2023] for:
#' - `duplicate_record_ids`: Any duplicated primary key `record_id` (expected `0`).
#' - `shared_names_distinct_codes`: Distinct `food_code` entries sharing the
#'   exact same Spanish `food_name_clean` (e.g., `"Cebiche de pescado"` in
#'   `SE 25` Entradas vs. `SS 59` Segundos; `"Chicha de jora"` in `H 4` vs. `SR 18`).
#' - `identical_nutrient_profiles`: Distinct `food_code` entries sharing
#'   identical values across all 22 nutritional components (e.g., 100% pure
#'   refined vegetable oils `D 3`--`D 5`).
#'
#' @param data Optional food composition tibble (defaults to [tpca2023]).
#' @return A named list of three tibbles (`$duplicate_record_ids`,
#'   `$shared_names_distinct_codes`, `$identical_nutrient_profiles`).
#'
#' @examples
#' dups <- data_duplicates()
#' dups$shared_names_distinct_codes
#' @export
data_duplicates <- function(data = NULL) {
  df <- if (is.null(data)) PeruFoodComp::tpca2023 else data
  nut_cols <- intersect(.nut_vars(), names(df))

  dup_ids <- df %>%
    dplyr::count(.data$record_id) %>%
    dplyr::filter(.data$n > 1L)

  shared_names <- df %>%
    dplyr::distinct(.data$food_group_code, .data$food_code, .data$food_name_clean) %>%
    dplyr::group_by(.data$food_name_clean) %>%
    dplyr::filter(dplyr::n() > 1L) %>%
    dplyr::ungroup() %>%
    dplyr::arrange(.data$food_name_clean, .data$food_code)

  # Hash 22 nutrient values across individual foods (Groups A-U)
  au <- df[df$record_type == "food", , drop = FALSE]
  prof_sig <- apply(au[, nut_cols, drop = FALSE], 1L, function(r) paste(ifelse(is.na(r), "NA", r), collapse = "|"))
  au$.sig <- prof_sig
  dup_profs <- au %>%
    dplyr::group_by(.data$.sig) %>%
    dplyr::filter(dplyr::n() > 1L) %>%
    dplyr::mutate(profile_cluster = dplyr::cur_group_id()) %>%
    dplyr::ungroup() %>%
    dplyr::select("profile_cluster", "food_code", "food_name_clean", "food_group_code", "energy_kcal", "protein", "fat") %>%
    dplyr::arrange(.data$profile_cluster, .data$food_code)

  list(
    duplicate_record_ids = dup_ids,
    shared_names_distinct_codes = shared_names,
    identical_nutrient_profiles = dup_profs
  )
}

#' Retrieve the Bilingual Data Dictionary of PeruFoodComp
#'
#' @description
#' Returns the complete 36-variable bilingual data dictionary for [tpca2023]
#' (or the 22-row FAO/INFOODS nutritional component dictionary when
#' `components_only = TRUE`), linking original Spanish names, standardized
#' English `snake_case` names, units, FAO/INFOODS identifiers, data types,
#' sources, and special value rules.
#'
#' @param language Output columns language focus: `"both"` (default), `"en"`, or
#'   `"es"`.
#' @param components_only Logical; if `TRUE`, returns [tpca_components] directly.
#'   Default `FALSE`.
#'
#' @return A tibble documenting all variables.
#'
#' @examples
#' head(data_dictionary())
#' data_dictionary(components_only = TRUE)[, 1:8]
#' @export
data_dictionary <- function(language = c("both", "en", "es"),
                            components_only = FALSE) {
  language <- match.arg(language)
  comp <- PeruFoodComp::tpca_components
  if (isTRUE(components_only)) return(comp)

  id_tbl <- tibble::tribble(
    ~variable_name,    ~spanish_name,                               ~english_name,                       ~unit,  ~infoods_tagname, ~data_type,  ~description_en,                                                         ~description_es,
    "record_id",       "Identificador \u00fanico de registro",       "Unique record primary key",         "-",    NA_character_,    "character", "Unique row key combining normalized food code and stratum.",            "Clave primaria \u00fanica por fila (c\u00f3digo + estrato).",
    "food_code",       "C\u00f3digo oficial TPCA",                   "Official TPCA alphanumeric code",   "-",    NA_character_,    "character", "Official alphanumeric code printed in TPCA 2023 (e.g. 'A 1', 'SE 1').", "C\u00f3digo alfanum\u00e9rico oficial impreso en TPCA 2023.",
    "food_code_norm",  "C\u00f3digo TPCA normalizado",               "Compact normalized TPCA code",      "-",    NA_character_,    "character", "Code without internal spaces (e.g. 'A1', 'SE1') for survey linkage.",   "C\u00f3digo sin espacios internos para vinculaci\u00f3n.",
    "food_name",       "Nombre oficial del alimento / preparaci\u00f3n", "Official Spanish food name",    "-",    NA_character_,    "character", "Verbatim Spanish denomination published in TPCA 2023.",                 "Denominaci\u00f3n oficial exacta en espa\u00f1ol (con asteriscos).",
    "food_name_clean", "Nombre limpio en espa\u00f1ol",              "Clean Spanish food name",           "-",    NA_character_,    "character", "Official Spanish denomination without trailing footnote asterisks.",    "Nombre oficial sin asteriscos finales de nota al pie.",
    "food_group_code", "C\u00f3digo de grupo alimentario",           "Food group letter code",            "-",    NA_character_,    "character", "Official TPCA group code (A-U for foods; S for preparations).",         "Letra oficial del grupo alimentario (A-U; S).",
    "food_group",      "Grupo alimentario",                         "Official Spanish food group",       "-",    NA_character_,    "character", "Official Spanish food group name (Table 1, p. 5).",                     "Nombre oficial del grupo alimentario (Tabla 1, p. 5).",
    "record_type",     "Tipo de registro",                          "Record category",                   "-",    NA_character_,    "character", "'food' (Groups A-U, n=1,125) or 'preparation' (Group S, n=1,103).",     "'food' (alimentos A-U) o 'preparation' (preparaciones S).",
    "subgroup_code",   "C\u00f3digo de subgrupo (Grupo S)",          "Preparation subgroup code",         "-",    NA_character_,    "character", "Group S prefix: SE, SS, SR, SB, SP (NA for Groups A-U).",               "Prefijo de subgrupo en Grupo S: SE, SS, SR, SB, SP.",
    "subgroup",        "Subgrupo de preparaci\u00f3n (Grupo S)",     "Preparation subgroup name",         "-",    NA_character_,    "character", "Group S subgroup name in Spanish (NA for Groups A-U).",                 "Subgrupo de preparaci\u00f3n en Grupo S.",
    "stratum",         "Estrato socioecon\u00f3mico (Grupo S)",      "Socioeconomic stratum (ENCONUT)",   "-",    NA_character_,    "character", "ENCONUT socioeconomic stratum A-E in Lima/Callao (NA otherwise).",      "Estrato socioecon\u00f3mico A-E (Encuesta ENCONUT INEI-CENAN)."
  )

  nut_tbl <- comp %>%
    dplyr::transmute(
      variable_name = .data$variable_name,
      spanish_name = .data$spanish_name,
      english_name = .data$english_name,
      unit = .data$unit_display,
      infoods_tagname = .data$infoods_tagname,
      data_type = "numeric",
      description_en = paste0(.data$method_en, " [0 = absent/trace; NA = unreported]."),
      description_es = paste0(.data$method_es, " [0 = ausente/trazas; NA = no reportado].")
    )

  prov_tbl <- tibble::tribble(
    ~variable_name, ~spanish_name,            ~english_name,           ~unit,  ~infoods_tagname, ~data_type,  ~description_en,                                                  ~description_es,
    "data_origin",  "Origen metodol\u00f3gico","Methodological origin", "-",    NA_character_,    "character", "Source origin (CENAN analysis, imputed foreign table, ENCONUT).", "Origen del dato (CENAN, tabla imputada o ENCONUT).",
    "source_note",  "Nota al pie original",   "Original footnote",     "-",    NA_character_,    "character", "Specific footnote text when marked with asterisks in PDF.",      "Texto de nota al pie para registros con asterisco.",
    "pdf_page",     "P\u00e1gina del PDF",    "Official PDF page",     "page", NA_character_,    "integer",   "Exact page number (16-185) in official TPCA 2023 PDF.",          "P\u00e1gina exacta (16-185) en el PDF oficial TPCA 2023."
  )

  dict <- dplyr::bind_rows(id_tbl, nut_tbl, prov_tbl)
  dict$source <- "Tablas Peruanas de Composici\u00f3n de Alimentos 2023 (INS/MINSA/CENAN)"

  if (language == "en") {
    return(dict[, c("variable_name", "english_name", "unit", "infoods_tagname",
                    "data_type", "description_en", "source")])
  }
  if (language == "es") {
    return(dict[, c("variable_name", "spanish_name", "unit", "infoods_tagname",
                    "data_type", "description_es", "source")])
  }
  dict
}

#' Audit Energy Unit Conversion and Atwater Consistency Across Records
#'
#' @description
#' Audits every record in [tpca2023] (or `data`) for:
#' 1. Agreement between published `energy_kj` and `round(energy_kcal * 4.184)`
#'    (TPCA 2023 p. 7 conversion rule).
#' 2. Agreement between published `energy_kcal` and general Atwater macronutrient
#'    energy (`4 * protein + 9 * fat + 4 * carbohydrate + [2 * fiber]`).
#'
#' @param data Optional food composition tibble (defaults to [tpca2023]).
#' @param kj_tol Tolerance in kJ above which `|energy_kj - round(energy_kcal * 4.184)|`
#'   is flagged (default `2`).
#' @param atwater_tol_kcal Tolerance in kcal above which divergence from general
#'   Atwater is flagged (default `25`).
#' @param flagged_only Logical; if `TRUE` (default), returns only records
#'   flagged on at least one criterion; `FALSE` returns all records.
#'
#' @return A tibble with `energy_kcal`, `energy_kj`, `expected_kj`, `kj_diff`,
#'   `atwater_kcal`, `atwater_diff_kcal`, `flag_kj`, and `flag_atwater`.
#'
#' @examples
#' head(data_check_energy())
#' @export
data_check_energy <- function(data = NULL,
                              kj_tol = 2,
                              atwater_tol_kcal = 25,
                              flagged_only = TRUE) {
  df <- if (is.null(data)) PeruFoodComp::tpca2023 else data
  has_fib <- !is.na(df$fiber) & !is.na(df$carbohydrate_available)
  cho_u <- ifelse(has_fib, df$carbohydrate_available, df$carbohydrate_total)
  atw_with_fib <- round(4 * df$protein + 9 * df$fat + 4 * cho_u + ifelse(has_fib, 2 * df$fiber, 0), 1)
  atw_no_fib   <- round(4 * df$protein + 9 * df$fat + 4 * cho_u, 1)
  # Use closer of with/without fiber energy since older entries may omit 2 kcal/g fiber
  closer_atw <- ifelse(abs(df$energy_kcal - atw_no_fib) < abs(df$energy_kcal - atw_with_fib),
                       atw_no_fib, atw_with_fib)

  exp_kj <- round(df$energy_kcal * 4.184)
  kj_diff <- df$energy_kj - exp_kj
  atw_diff <- round(df$energy_kcal - closer_atw, 1)

  out <- tibble::tibble(
    record_id = df$record_id,
    food_code = df$food_code,
    food_name_clean = df$food_name_clean,
    food_group_code = df$food_group_code,
    pdf_page = df$pdf_page,
    energy_kcal = df$energy_kcal,
    energy_kj = df$energy_kj,
    expected_kj = exp_kj,
    kj_diff = kj_diff,
    atwater_kcal = closer_atw,
    atwater_diff_kcal = atw_diff,
    flag_kj = !is.na(kj_diff) & abs(kj_diff) > kj_tol,
    flag_atwater = !is.na(atw_diff) & abs(atw_diff) > atwater_tol_kcal
  )

  if (isTRUE(flagged_only)) {
    out <- out[out$flag_kj | out$flag_atwater, , drop = FALSE]
  }
  out
}

#' Export Food Composition or Analysis Tables with Mandatory Source Attribution
#'
#' @description
#' Exports any `PeruFoodComp` dataset or analysis result to Excel (`.xlsx`),
#' CSV (`.csv`), or R binary (`.rds`), automatically attaching complete
#' bibliographic attribution to the *Tablas Peruanas de Composicion de Alimentos
#' 2023* (INS/MINSA/CENAN), software metadata, and institutional independence
#' notice:
#' - **`.xlsx`**: Creates a multi-sheet workbook containing `"Data"`,
#'   `"Attribution_and_Credits"`, and `"Variable_Dictionary"`.
#' - **`.csv`**: Writes a standard UTF-8 RFC-4180 `.csv` file accompanied by a
#'   companion `<basename>_ATTRIBUTION.txt` metadata file in the same directory
#'   (when `include_metadata = TRUE`).
#' - **`.rds`**: Embeds `attr(x, "tpca_attribution")` inside the serialized R object.
#'
#' @param data Data frame / tibble to export (defaults to [tpca2023] if `NULL`).
#' @param path Target file path ending in `.xlsx`, `.csv`, or `.rds`.
#' @param format File format: `"auto"` (inferred from `path` extension), `"xlsx"`,
#'   `"csv"`, or `"rds"`.
#' @param include_metadata Logical; attach source attribution and dictionary
#'   metadata (default `TRUE`).
#'
#' @return Invisibly returns the normalized `path` of the written file.
#'
#' @examples
#' tmp_xlsx <- tempfile(fileext = ".xlsx")
#' data_export(head(tpca2023, 10), path = tmp_xlsx)
#' file.exists(tmp_xlsx)
#' unlink(tmp_xlsx)
#' @export
data_export <- function(data = NULL,
                        path,
                        format = c("auto", "xlsx", "csv", "rds"),
                        include_metadata = TRUE) {
  format <- match.arg(format)
  if (missing(path) || is.null(path) || !is.character(path) ||
      length(path) != 1L || is.na(path) || !nzchar(trimws(path))) {
    stop("`path` must be explicitly provided as a non-empty file path string (e.g., `file.path(tempdir(), \"export.xlsx\")`).",
         call. = FALSE)
  }
  df <- if (is.null(data)) PeruFoodComp::tpca2023 else data
  if (!is.data.frame(df)) {
    stop("`data` must be a data frame or tibble.", call. = FALSE)
  }

  fmt <- if (format == "auto") {
    ext <- tolower(tools::file_ext(path))
    if (!(ext %in% c("xlsx", "csv", "rds"))) {
      stop("Could not infer format from `path`; use `.xlsx`, `.csv`, or `.rds`, or set `format`.",
           call. = FALSE)
    }
    ext
  } else {
    format
  }

  md <- PeruFoodComp::tpca_metadata
  meta_tbl <- tibble::tibble(
    Field = c(
      "Primary Data Source",
      "Original Data Authors",
      "Responsible Institutions",
      "Edition and Publication Year",
      "ISBN / Legal Deposit",
      "Official Source URL",
      "Reproduction Conditions",
      "Software Package & Developer",
      "Institutional Independence Notice",
      "Export Timestamp (UTC)"
    ),
    Value = c(
      md$source_title_header,
      paste(md$authors, collapse = "; "),
      paste(unlist(md$institutions), collapse = " | "),
      md$edition,
      paste0("ISBN ", md$isbn, " | Dep\u00f3sito Legal BNP ", md$legal_deposit_bnp),
      md$official_urls[["ins"]],
      md$reproduction_terms_es,
      "PeruFoodComp v0.1.0 (R package by Akram Hern\u00e1ndez-V\u00e1squez; MIT software license)",
      md$package_attribution$independence_disclaimer_es,
      format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
    )
  )

  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)

  if (fmt == "xlsx") {
    wb <- openxlsx::createWorkbook()
    openxlsx::addWorksheet(wb, "Data")
    openxlsx::writeDataTable(wb, "Data", df)
    if (isTRUE(include_metadata)) {
      openxlsx::addWorksheet(wb, "Attribution_and_Credits")
      openxlsx::writeDataTable(wb, "Attribution_and_Credits", meta_tbl)
      openxlsx::addWorksheet(wb, "Variable_Dictionary")
      openxlsx::writeDataTable(wb, "Variable_Dictionary", data_dictionary("both"))
    }
    openxlsx::saveWorkbook(wb, file = path, overwrite = TRUE)
  } else if (fmt == "csv") {
    utils::write.csv(df, file = path, row.names = FALSE, fileEncoding = "UTF-8")
    if (isTRUE(include_metadata)) {
      sidecar <- paste0(tools::file_path_sans_ext(path), "_ATTRIBUTION.txt")
      lines_out <- paste0(meta_tbl$Field, ": ", meta_tbl$Value)
      writeLines(lines_out, con = sidecar, useBytes = FALSE)
    }
  } else if (fmt == "rds") {
    if (isTRUE(include_metadata)) {
      attr(df, "tpca_attribution") <- meta_tbl
    }
    saveRDS(df, file = path)
  }

  invisible(path)
}
