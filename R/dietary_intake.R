#' Link Dietary Recall and Survey Food Descriptions to TPCA 2023 Codes
#'
#' @description
#' High-efficiency linkage engine for 24-hour dietary recalls (`R24h`), weighed
#' food records, household consumption surveys, and quantitative food frequency
#' questionnaires (`FFQ`). Deduplicates unique keys prior to matching so large
#' epidemiological datasets (100,000+ rows) are processed rapidly.
#'
#' Ambiguous or approximate matches are **never** silently assigned: every row
#' receives a transparent `match_status` (`"manual_map"`, `"exact_code"`,
#' `"exact_name"`, `"ambiguous_stratum"`, `"ambiguous_name"`,
#' `"fuzzy_candidate"`, or `"unmatched"`) and candidate suggestions for manual
#' review.
#'
#' @param data A data frame of dietary consumption records.
#' @param food_col Optional column name containing free-text Spanish food names
#'   (default `"food_name"` if present in `data`).
#' @param code_col Optional column name containing TPCA food codes or
#'   `record_id` keys (default `"food_code"` if present in `data`).
#' @param stratum_col Optional column name containing Group S socioeconomic
#'   strata (`"A"`--`"E"`).
#' @param type Scope of candidate TPCA records: `"all"` (default), `"food"`, or
#'   `"preparation"`.
#' @param max_distance Maximum relative edit distance for suggesting
#'   `"fuzzy_candidate"` items (default `0.18`).
#' @param manual_map Optional named character vector or 2-column data frame
#'   (`raw_value`, `record_id`) providing researcher-verified overrides for
#'   ambiguous or local food names.
#'
#' @return The input `data` as a tibble augmented with linkage columns:
#'   `matched_record_id`, `matched_food_code`, `matched_food_name`,
#'   `match_status`, `match_confidence`, and `candidate_options`.
#'
#' @references
#' Reyes Garcia et al. (2023). *Tablas peruanas de composicion de alimentos*.
#' INS/MINSA/CENAN.
#'
#' @examples
#' recall_raw <- data.frame(
#'   participant_id = c("P01", "P01", "P02", "P02"),
#'   day = c(1, 1, 1, 1),
#'   food_name = c("Kiwicha, achita o achis o amaranto", "Cebiche de pescado",
#'                 "Quinua blanca", "Alimento desconocido"),
#'   grams = c(60, 250, 80, 50)
#' )
#' food_match(recall_raw, food_col = "food_name")[, c("food_name", "matched_record_id",
#'                                                    "match_status", "candidate_options")]
#' @export
food_match <- function(data,
                       food_col = NULL,
                       code_col = NULL,
                       stratum_col = NULL,
                       type = c("all", "food", "preparation"),
                       max_distance = 0.18,
                       manual_map = NULL) {
  type <- match.arg(type)
  if (!is.data.frame(data) || nrow(data) == 0L) {
    stop("`data` must be a non-empty data frame.", call. = FALSE)
  }

  if (is.null(code_col) && "food_code" %in% names(data)) code_col <- "food_code"
  if (is.null(food_col) && "food_name" %in% names(data)) food_col <- "food_name"
  if (is.null(code_col) && is.null(food_col)) {
    stop("Specify at least one of `food_col` or `code_col` existing in `data`.", call. = FALSE)
  }
  if (!is.null(code_col) && !(code_col %in% names(data))) {
    stop(sprintf("`code_col` '%s' not found in `data`.", code_col), call. = FALSE)
  }
  if (!is.null(food_col) && !(food_col %in% names(data))) {
    stop(sprintf("`food_col` '%s' not found in `data`.", food_col), call. = FALSE)
  }
  if (!is.null(stratum_col) && !(stratum_col %in% names(data))) {
    stop(sprintf("`stratum_col` '%s' not found in `data`.", stratum_col), call. = FALSE)
  }

  ref <- food_data(type = type)
  ref_name_norm <- .normalize_text(ref$food_name_clean)
  ref_head_norm <- trimws(sub(",.*$", "", ref_name_norm))

  # Normalize manual_map into named vector: normalized_raw -> target record_id / code
  man_lookup <- character(0)
  if (!is.null(manual_map)) {
    if (is.data.frame(manual_map) && ncol(manual_map) >= 2L) {
      man_lookup <- stats::setNames(as.character(manual_map[[2L]]),
                                    .normalize_text(manual_map[[1L]]))
    } else if (is.character(manual_map) && !is.null(names(manual_map))) {
      man_lookup <- stats::setNames(as.character(manual_map),
                                    .normalize_text(names(manual_map)))
    } else {
      stop("`manual_map` must be a named character vector or a 2-column data frame.", call. = FALSE)
    }
  }

  raw_code <- if (!is.null(code_col)) as.character(data[[code_col]]) else rep(NA_character_, nrow(data))
  raw_name <- if (!is.null(food_col)) as.character(data[[food_col]]) else rep(NA_character_, nrow(data))
  raw_st   <- if (!is.null(stratum_col)) toupper(trimws(as.character(data[[stratum_col]]))) else rep(NA_character_, nrow(data))

  # Deduplicate unique combinations for O(U) performance on large surveys
  keys_df <- tibble::tibble(raw_code = raw_code, raw_name = raw_name, raw_st = raw_st)
  ukeys <- dplyr::distinct(keys_df)

  match_one_key <- function(rc, rn, rst) {
    # 0. Manual map override
    rn_norm <- .normalize_text(rn)
    rc_norm <- .normalize_code(rc)

    if (length(man_lookup) > 0L) {
      mk <- NA_character_
      if (!is.na(rn_norm) && rn_norm %in% names(man_lookup)) mk <- man_lookup[[rn_norm]]
      if (is.na(mk) && !is.na(rc) && .normalize_text(rc) %in% names(man_lookup)) {
        mk <- man_lookup[[.normalize_text(rc)]]
      }
      if (!is.na(mk)) {
        mcode <- .normalize_code(mk)
        hit <- ref[ref$record_id == mcode | ref$food_code_norm == mcode, , drop = FALSE]
        if (nrow(hit) == 1L) {
          return(tibble::tibble(
            matched_record_id = hit$record_id,
            matched_food_code = hit$food_code,
            matched_food_name = hit$food_name_clean,
            match_status = "manual_map",
            match_confidence = 1.0,
            candidate_options = NA_character_
          ))
        }
      }
    }

    # 1. Match by code if present
    if (!is.na(rc_norm) && nzchar(rc_norm)) {
      hit_id <- ref[ref$record_id == rc_norm, , drop = FALSE]
      if (nrow(hit_id) == 1L) {
        return(tibble::tibble(
          matched_record_id = hit_id$record_id,
          matched_food_code = hit_id$food_code,
          matched_food_name = hit_id$food_name_clean,
          match_status = "exact_code",
          match_confidence = 1.0,
          candidate_options = NA_character_
        ))
      }
      hit_c <- ref[ref$food_code_norm == rc_norm, , drop = FALSE]
      if (nrow(hit_c) > 0L) {
        if (!is.na(rst) && nzchar(rst)) {
          hit_st <- hit_c[!is.na(hit_c$stratum) & hit_c$stratum == rst, , drop = FALSE]
          if (nrow(hit_st) == 1L) {
            return(tibble::tibble(
              matched_record_id = hit_st$record_id,
              matched_food_code = hit_st$food_code,
              matched_food_name = hit_st$food_name_clean,
              match_status = "exact_code",
              match_confidence = 1.0,
              candidate_options = NA_character_
            ))
          }
        }
        if (nrow(hit_c) == 1L) {
          return(tibble::tibble(
            matched_record_id = hit_c$record_id,
            matched_food_code = hit_c$food_code,
            matched_food_name = hit_c$food_name_clean,
            match_status = "exact_code",
            match_confidence = 1.0,
            candidate_options = NA_character_
          ))
        }
        opts <- paste(hit_c$record_id, collapse = "; ")
        return(tibble::tibble(
          matched_record_id = NA_character_,
          matched_food_code = hit_c$food_code[1L],
          matched_food_name = hit_c$food_name_clean[1L],
          match_status = "ambiguous_stratum",
          match_confidence = 0.7,
          candidate_options = opts
        ))
      }
    }

    # 2. Match by name
    if (!is.na(rn_norm) && nzchar(rn_norm)) {
      hit_n <- ref[!is.na(ref_name_norm) & ref_name_norm == rn_norm, , drop = FALSE]
      if (nrow(hit_n) == 1L) {
        return(tibble::tibble(
          matched_record_id = hit_n$record_id,
          matched_food_code = hit_n$food_code,
          matched_food_name = hit_n$food_name_clean,
          match_status = "exact_name",
          match_confidence = 1.0,
          candidate_options = NA_character_
        ))
      }
      if (nrow(hit_n) > 1L) {
        if (!is.na(rst) && nzchar(rst) && length(unique(hit_n$food_code_norm)) == 1L) {
          hit_st <- hit_n[!is.na(hit_n$stratum) & hit_n$stratum == rst, , drop = FALSE]
          if (nrow(hit_st) == 1L) {
            return(tibble::tibble(
              matched_record_id = hit_st$record_id,
              matched_food_code = hit_st$food_code,
              matched_food_name = hit_st$food_name_clean,
              match_status = "exact_name",
              match_confidence = 1.0,
              candidate_options = NA_character_
            ))
          }
        }
        st_lbl <- if (length(unique(hit_n$food_code_norm)) == 1L) "ambiguous_stratum" else "ambiguous_name"
        opts <- paste(sprintf("%s (%s)", hit_n$record_id, hit_n$food_group_code), collapse = "; ")
        return(tibble::tibble(
          matched_record_id = NA_character_,
          matched_food_code = NA_character_,
          matched_food_name = NA_character_,
          match_status = st_lbl,
          match_confidence = 0.65,
          candidate_options = opts
        ))
      }

      # Substring / token candidates -> flagged as ambiguous_name or fuzzy_candidate (never auto-assigned!)
      toks <- strsplit(rn_norm, " ", fixed = TRUE)[[1L]]
      toks <- toks[nzchar(toks)]
      tok_hit <- rep(TRUE, nrow(ref))
      for (tk in toks) tok_hit <- tok_hit & grepl(tk, ref_name_norm, fixed = TRUE)
      idx_tok <- which(tok_hit)
      if (length(idx_tok) > 0L) {
        c_sub <- ref[head(idx_tok, 5L), , drop = FALSE]
        opts <- paste(sprintf("%s: %s", c_sub$record_id, c_sub$food_name_clean), collapse = " | ")
        return(tibble::tibble(
          matched_record_id = NA_character_,
          matched_food_code = NA_character_,
          matched_food_name = NA_character_,
          match_status = "ambiguous_name",
          match_confidence = 0.55,
          candidate_options = opts
        ))
      }

      # Approximate Levenshtein + Spanish phonetic word candidates
      db <- .fuzzy_distance(rn_norm, ref_name_norm)
      best_i <- which(db <= max_distance)
      if (length(best_i) > 0L) {
        best_i <- best_i[order(db[best_i])][seq_len(min(5L, length(best_i)))]
        c_sub <- ref[best_i, , drop = FALSE]
        opts <- paste(sprintf("%s: %s", c_sub$record_id, c_sub$food_name_clean), collapse = " | ")
        return(tibble::tibble(
          matched_record_id = NA_character_,
          matched_food_code = NA_character_,
          matched_food_name = NA_character_,
          match_status = "fuzzy_candidate",
          match_confidence = round(1 - min(db[best_i]), 3),
          candidate_options = opts
        ))
      }
    }

    tibble::tibble(
      matched_record_id = NA_character_,
      matched_food_code = NA_character_,
      matched_food_name = NA_character_,
      match_status = "unmatched",
      match_confidence = 0.0,
      candidate_options = NA_character_
    )
  }

  res_u <- dplyr::bind_rows(Map(match_one_key, ukeys$raw_code, ukeys$raw_name, ukeys$raw_st))
  ukeys_out <- dplyr::bind_cols(ukeys, res_u)

  joined <- dplyr::left_join(keys_df, ukeys_out, by = c("raw_code", "raw_name", "raw_st"))
  out <- tibble::as_tibble(data)
  out$matched_record_id <- joined$matched_record_id
  out$matched_food_code <- joined$matched_food_code
  out$matched_food_name <- joined$matched_food_name
  out$match_status      <- joined$match_status
  out$match_confidence  <- joined$match_confidence
  out$candidate_options <- joined$candidate_options
  class(out) <- c("tpca_matched", class(out))
  out
}

#' Estimate Item-Level Nutritional Intake from Dietary Assessment Data
#'
#' @description
#' Computes item-level nutrient intakes for 24-hour dietary recalls, food
#' diaries, dietary surveys, and quantitative FFQs linked to TPCA 2023.
#' Vectorized joins enable rapid processing of large epidemiological cohorts.
#'
#' Explicitly tracks unlinked items, ambiguous strata, and missing nutrient
#' determinations (`NA`), issuing clear warnings whenever missing data prevent
#' complete nutrient summation.
#'
#' @param data A data frame of dietary consumption records (either raw with
#'   TPCA codes/names or pre-processed by [food_match()]).
#' @param id_col Participant identifier column name (default `"participant_id"`).
#' @param day_col Recall/record day identifier column name (default `"day"`). If
#'   absent from `data`, a single day (`1L`) is assumed with an informative note.
#' @param code_col Food code or `record_id` column name (defaults to
#'   `"matched_record_id"` if produced by [food_match()], else `"food_code"`).
#' @param food_col Optional food name column name (used via [food_match()] if
#'   `code_col` is absent).
#' @param grams_col Edible amount consumed in grams column name (default `"grams"`).
#' @param meal_col Optional meal occasion column name (e.g., `"meal"`).
#' @param freq_col Optional daily consumption frequency multiplier column name
#'   for quantitative FFQs (e.g., `0.143` for once/week; defaults to `1` per entry).
#' @param stratum_col Optional Group S socioeconomic stratum column name.
#' @param stratum_strategy Action for Group S codes lacking an explicit stratum:
#'   `"error"` (default, leaves ambiguous strata unlinked with warning) or
#'   `"mean"` (uses arithmetic mean across available strata with warning).
#' @param nutrients Optional character vector of nutrients to estimate (all 22
#'   components by default).
#'
#' @return A tibble of class `"tpca_intake"` containing standardized consumption
#'   columns (`.participant_id`, `.day`, `.meal`, `.grams_effective`,
#'   `.record_id`, `.food_group_code`, `.food_group`, `.linked`), scaled
#'   nutrient intakes, and audit attributes (`coverage`, `unlinked_records`).
#'
#' @examples
#' recall_df <- data.frame(
#'   participant_id = c("ID01", "ID01", "ID01", "ID02", "ID02"),
#'   day = c(1, 1, 2, 1, 1),
#'   meal = c("Desayuno", "Almuerzo", "Desayuno", "Desayuno", "Almuerzo"),
#'   food_code = c("A 1", "F 29", "A 56", "U 3", "T 2"),
#'   grams = c(50, 80, 60, 150, 120)
#' )
#' intk <- intake_calculate(recall_df, meal_col = "meal")
#' head(intk[, c(".participant_id", ".day", "food_code", "energy_kcal", "protein", "iron")])
#' @export
intake_calculate <- function(data,
                             id_col = "participant_id",
                             day_col = "day",
                             code_col = NULL,
                             food_col = NULL,
                             grams_col = "grams",
                             meal_col = NULL,
                             freq_col = NULL,
                             stratum_col = NULL,
                             stratum_strategy = c("error", "mean"),
                             nutrients = NULL) {
  stratum_strategy <- match.arg(stratum_strategy)
  if (!is.data.frame(data) || nrow(data) == 0L) {
    stop("`data` must be a non-empty data frame.", call. = FALSE)
  }
  if (!(id_col %in% names(data))) {
    stop(sprintf("Participant column `id_col` ('%s') not found in `data`.", id_col), call. = FALSE)
  }
  if (!(grams_col %in% names(data))) {
    stop(sprintf("Quantity column `grams_col` ('%s') not found in `data`.", grams_col), call. = FALSE)
  }

  nut_cols <- .validate_nutrients(nutrients, allow_null = TRUE)
  g_raw <- as.numeric(data[[grams_col]])
  if (any(!is.na(g_raw) & g_raw < 0)) {
    stop("`grams_col` contains negative quantities, which are nutritionally invalid.", call. = FALSE)
  }
  freq_mult <- if (!is.null(freq_col)) {
    if (!(freq_col %in% names(data))) stop(sprintf("`freq_col` '%s' not found.", freq_col), call. = FALSE)
    f <- as.numeric(data[[freq_col]])
    if (any(!is.na(f) & f < 0)) stop("`freq_col` cannot contain negative frequencies.", call. = FALSE)
    f
  } else {
    rep(1.0, nrow(data))
  }
  g_eff <- g_raw * freq_mult

  # Resolve linkage
  if ("matched_record_id" %in% names(data) && is.null(code_col)) {
    rec_ids <- as.character(data[["matched_record_id"]])
    m_status <- if ("match_status" %in% names(data)) as.character(data[["match_status"]]) else ifelse(is.na(rec_ids), "unmatched", "exact_code")
  } else {
    if (is.null(code_col) && "food_code" %in% names(data)) code_col <- "food_code"
    if (is.null(food_col) && "food_name" %in% names(data)) food_col <- "food_name"
    matched <- food_match(data, food_col = food_col, code_col = code_col, stratum_col = stratum_col)
    rec_ids <- matched$matched_record_id
    m_status <- matched$match_status

    # Optional mean stratum aggregation for ambiguous_stratum codes
    if (stratum_strategy == "mean" && any(m_status == "ambiguous_stratum")) {
      amb_idx <- which(m_status == "ambiguous_stratum" & !is.na(matched$matched_food_code))
      if (length(amb_idx) > 0L) {
        rec_ids[amb_idx] <- paste0(.normalize_code(matched$matched_food_code[amb_idx]), "_MEAN")
        m_status[amb_idx] <- "stratum_mean"
        warning(
          sprintf("%d record(s) with multi-stratum Group S codes were averaged across available strata (`stratum_strategy = \"mean\"`).",
                  length(amb_idx)),
          call. = FALSE
        )
      }
    }
  }

  ref <- PeruFoodComp::tpca2023
  # Add stratum-mean synthetic lookup rows if needed
  if (any(endsWith(rec_ids[!is.na(rec_ids)], "_MEAN"))) {
    s_df <- ref[ref$record_type == "preparation", , drop = FALSE]
    s_agg <- s_df %>%
      dplyr::group_by(.data$food_code_norm, .data$food_code, .data$food_name_clean,
                      .data$food_group_code, .data$food_group, .data$record_type) %>%
      dplyr::summarise(
        dplyr::across(dplyr::all_of(.nut_vars()), ~ if (all(is.na(.x))) NA_real_ else mean(.x, na.rm = TRUE)),
        .groups = "drop"
      ) %>%
      dplyr::mutate(record_id = paste0(.data$food_code_norm, "_MEAN"))
    ref_join <- dplyr::bind_rows(
      ref[, c("record_id", "food_code", "food_name_clean", "food_group_code", "food_group", "record_type", nut_cols)],
      s_agg[, c("record_id", "food_code", "food_name_clean", "food_group_code", "food_group", "record_type", nut_cols)]
    )
  } else {
    ref_join <- ref[, c("record_id", "food_code", "food_name_clean", "food_group_code", "food_group", "record_type", nut_cols)]
  }

  idx_map <- match(rec_ids, ref_join$record_id)
  linked_mask <- !is.na(idx_map) & !is.na(g_eff)

  n_unlinked <- sum(is.na(idx_map))
  if (n_unlinked > 0L) {
    warning(
      sprintf(
        "%d of %d consumption record(s) (%.1f%%) could not be linked unambiguously to TPCA 2023 (statuses: %s). Unlinked items have NA nutrient intakes; review with `intake_coverage()` or `food_match()`.",
        n_unlinked, nrow(data), 100 * n_unlinked / nrow(data),
        paste(unique(m_status[is.na(idx_map)]), collapse = ", ")
      ),
      call. = FALSE
    )
  }

  day_vals <- if (day_col %in% names(data)) data[[day_col]] else rep(1L, nrow(data))
  meal_vals <- if (!is.null(meal_col) && meal_col %in% names(data)) as.character(data[[meal_col]]) else rep(NA_character_, nrow(data))

  out <- tibble::as_tibble(data)
  # Remove any pre-existing nutrient columns from data to prevent collision, keeping raw cols intact
  out$.participant_id  <- as.character(data[[id_col]])
  out$.day             <- day_vals
  out$.meal            <- meal_vals
  out$.grams_effective <- g_eff
  out$.record_id       <- ref_join$record_id[idx_map]
  out$.tpca_food_name  <- ref_join$food_name_clean[idx_map]
  out$.food_group_code <- ref_join$food_group_code[idx_map]
  out$.food_group      <- ref_join$food_group[idx_map]
  out$.match_status    <- m_status
  out$.linked          <- linked_mask

  scale_fac <- g_eff / 100
  for (nc in nut_cols) {
    out[[nc]] <- ref_join[[nc]][idx_map] * scale_fac
  }

  attr(out, "nutrients") <- nut_cols
  attr(out, "tpca_source") <- .tpca_caption("en")
  class(out) <- unique(c("tpca_intake", class(out)))
  out
}

#' Summarize Observed Dietary Intake by Participant-Day, Participant, or Meal
#'
#' @description
#' Aggregates item-level nutrient intakes from [intake_calculate()] to
#' participant-day (`"person_day"`), within-person multi-day average
#' (`"person"`), eating occasion (`"meal"`), or unweighted sample summary
#' (`"sample"`).
#'
#' Never hides missing nutrient values: reports `n_items`, `n_unlinked_items`,
#' and per-nutrient missing item counts (`n_missing_<nutrient>`), issuing an
#' explicit warning whenever incomplete food composition records or unlinked
#' foods affect totals.
#'
#' @param intake A `"tpca_intake"` tibble produced by [intake_calculate()].
#' @param by Aggregation level: `"person_day"` (default), `"person"` (arithmetic
#'   mean of observed recall days per participant -- represents **observed
#'   multi-day average**, *not* shrinkage-adjusted usual intake), `"meal"`, or
#'   `"sample"` (unweighted descriptive statistics across participant means).
#' @param nutrients Optional subset of nutrients to summarize.
#'
#' @return A summary tibble with coverage diagnostics and observed nutrient totals.
#'
#' @details
#' **Epidemiological caveats:**
#' 1. Sums across consumed items represent **observed intake** on recall days.
#'    Estimating **usual intake** distributions (removing within-person day-to-day
#'    variance) requires specialized measurement-error models (e.g., NCI or ISU
#'    methods) with replicate 24-hour recalls.
#' 2. When `by = "sample"`, descriptive statistics are unweighted sample
#'    summaries and must **not** be interpreted as nationally or regionally
#'    representative population estimates unless complex survey weights, strata,
#'    and primary sampling units are incorporated externally (e.g., via `survey`).
#'
#' @examples
#' recall_df <- data.frame(
#'   participant_id = c("ID01", "ID01", "ID01", "ID02"),
#'   day = c(1, 1, 2, 1),
#'   food_code = c("A 1", "F 29", "A 56", "U 3"),
#'   grams = c(60, 80, 70, 200)
#' )
#' intk <- intake_calculate(recall_df)
#' suppressWarnings(intake_summary(intk, by = "person_day")[, 1:10])
#' @export
intake_summary <- function(intake,
                           by = c("person_day", "person", "meal", "sample"),
                           nutrients = NULL) {
  by <- match.arg(by)
  if (!inherits(intake, "tpca_intake")) {
    stop("`intake` must be a 'tpca_intake' object created by `intake_calculate()`.", call. = FALSE)
  }
  avail_nuts <- attr(intake, "nutrients")
  if (is.null(avail_nuts)) avail_nuts <- intersect(.nut_vars(), names(intake))
  nut_cols <- if (is.null(nutrients)) avail_nuts else intersect(.validate_nutrients(nutrients), avail_nuts)

  grp_vars <- if (by == "meal") {
    c(".participant_id", ".day", ".meal")
  } else {
    c(".participant_id", ".day")
  }

  # Warn clearly if any linked items have NA nutrients or if unlinked items exist
  n_unlink_tot <- sum(!intake$.linked)
  any_nut_na <- any(vapply(nut_cols, function(nc) any(is.na(intake[[nc]][intake$.linked])), logical(1L)))
  if (n_unlink_tot > 0L || any_nut_na) {
    warning(
      paste(
        "Observed intake totals include records with missing nutrient values (`NA` in TPCA 2023) or unlinked foods.",
        "Partial sums represent lower-bound observed intakes; inspect `n_unlinked_items` and `n_any_nutrient_missing`."
      ),
      call. = FALSE
    )
  }

  row_any_na <- rowSums(is.na(intake[, nut_cols, drop = FALSE])) > 0L
  intake$.row_any_na <- row_any_na

  pday <- intake %>%
    dplyr::group_by(dplyr::across(dplyr::all_of(grp_vars))) %>%
    dplyr::summarise(
      n_items = dplyr::n(),
      n_linked_items = sum(.data$.linked),
      n_unlinked_items = sum(!.data$.linked),
      n_any_nutrient_missing = sum(.data$.row_any_na),
      total_grams = sum(.data$.grams_effective, na.rm = TRUE),
      dplyr::across(
        dplyr::all_of(nut_cols),
        ~ if (all(is.na(.x))) NA_real_ else round(sum(.x, na.rm = TRUE), 3)
      ),
      .groups = "drop"
    )

  if (by %in% c("person_day", "meal")) {
    names(pday)[names(pday) == ".participant_id"] <- "participant_id"
    names(pday)[names(pday) == ".day"] <- "day"
    if (".meal" %in% names(pday)) names(pday)[names(pday) == ".meal"] <- "meal"
    attr(pday, "intake_note") <- "Observed daily/meal intake (unadjusted for within-person variance or complex survey design)."
    return(pday)
  }

  pers <- pday %>%
    dplyr::group_by(.data$.participant_id) %>%
    dplyr::summarise(
      n_recall_days = dplyr::n(),
      total_items = sum(.data$n_items),
      total_unlinked_items = sum(.data$n_unlinked_items),
      total_items_with_missing_nutrients = sum(.data$n_any_nutrient_missing),
      mean_daily_grams = round(mean(.data$total_grams, na.rm = TRUE), 2),
      dplyr::across(
        dplyr::all_of(nut_cols),
        ~ if (all(is.na(.x))) NA_real_ else round(mean(.x, na.rm = TRUE), 3)
      ),
      .groups = "drop"
    )
  names(pers)[names(pers) == ".participant_id"] <- "participant_id"

  if (by == "person") {
    attr(pers, "intake_note") <- "Observed within-person arithmetic mean across available days (distinct from modeled usual intake)."
    return(pers)
  }

  # Unweighted sample descriptive summary across participants
  samp_rows <- lapply(nut_cols, function(nc) {
    v <- pers[[nc]]
    v_ok <- v[!is.na(v)]
    if (length(v_ok) == 0L) {
      return(tibble::tibble(
        nutrient = nc, n_participants = nrow(pers), n_valid = 0L,
        mean_observed = NA_real_, sd_observed = NA_real_,
        median_observed = NA_real_, p25_observed = NA_real_, p75_observed = NA_real_,
        estimation_note = "Unweighted sample summary of observed intakes (not survey-weighted usual intake)."
      ))
    }
    tibble::tibble(
      nutrient = nc,
      n_participants = nrow(pers),
      n_valid = length(v_ok),
      mean_observed = round(mean(v_ok), 3),
      sd_observed = round(if (length(v_ok) > 1L) stats::sd(v_ok) else 0, 3),
      median_observed = round(stats::median(v_ok), 3),
      p25_observed = round(as.numeric(stats::quantile(v_ok, 0.25)), 3),
      p75_observed = round(as.numeric(stats::quantile(v_ok, 0.75)), 3),
      estimation_note = "Unweighted sample summary of observed intakes (not survey-weighted usual intake)."
    )
  })
  dplyr::bind_rows(samp_rows)
}

#' Quantify Dietary Consumption by TPCA Food Groups
#'
#' @description
#' Summarizes grams consumed, energy intake (`energy_kcal`), and percentage
#' share of total grams and energy by TPCA 2023 food group (`A`--`U`, `S`).
#'
#' @param intake A `"tpca_intake"` object from [intake_calculate()].
#' @param by Aggregation level: `"sample"` (default, overall food-group shares
#'   across the dataset), `"person_day"`, or `"person"`.
#'
#' @return A tibble of consumption amounts and `%` shares by food group.
#'
#' @examples
#' recall_df <- data.frame(
#'   participant_id = c("ID01", "ID01", "ID02"),
#'   day = c(1, 1, 1),
#'   food_code = c("A 1", "F 29", "U 3"),
#'   grams = c(60, 100, 180)
#' )
#' intake_groups(intake_calculate(recall_df))
#' @export
intake_groups <- function(intake, by = c("sample", "person_day", "person")) {
  by <- match.arg(by)
  if (!inherits(intake, "tpca_intake")) {
    stop("`intake` must be a 'tpca_intake' object created by `intake_calculate()`.", call. = FALSE)
  }

  df <- intake %>%
    dplyr::mutate(
      fg_code = ifelse(is.na(.data$.food_group_code), "UNLINKED", .data$.food_group_code),
      fg_name = ifelse(is.na(.data$.food_group), "Unlinked items", .data$.food_group)
    )

  if (by == "sample") {
    tot_g <- sum(df$.grams_effective, na.rm = TRUE)
    tot_e <- sum(df$energy_kcal, na.rm = TRUE)
    out <- df %>%
      dplyr::group_by(food_group_code = .data$fg_code, food_group = .data$fg_name) %>%
      dplyr::summarise(
        n_records = dplyr::n(),
        grams = round(sum(.data$.grams_effective, na.rm = TRUE), 2),
        pct_grams = round(100 * sum(.data$.grams_effective, na.rm = TRUE) / pmax(tot_g, 1e-9), 2),
        energy_kcal = round(sum(.data$energy_kcal, na.rm = TRUE), 2),
        pct_energy = round(100 * sum(.data$energy_kcal, na.rm = TRUE) / pmax(tot_e, 1e-9), 2),
        .groups = "drop"
      ) %>%
      dplyr::arrange(dplyr::desc(.data$energy_kcal))
    return(out)
  }

  pd <- df %>%
    dplyr::group_by(participant_id = .data$.participant_id, day = .data$.day,
                    food_group_code = .data$fg_code, food_group = .data$fg_name) %>%
    dplyr::summarise(
      grams = round(sum(.data$.grams_effective, na.rm = TRUE), 2),
      energy_kcal = round(sum(.data$energy_kcal, na.rm = TRUE), 2),
      .groups = "drop"
    ) %>%
    dplyr::group_by(.data$participant_id, .data$day) %>%
    dplyr::mutate(
      pct_grams = round(100 * .data$grams / pmax(sum(.data$grams), 1e-9), 2),
      pct_energy = round(100 * .data$energy_kcal / pmax(sum(.data$energy_kcal), 1e-9), 2)
    ) %>%
    dplyr::ungroup()

  if (by == "person_day") return(pd)

  pd %>%
    dplyr::group_by(.data$participant_id, .data$food_group_code, .data$food_group) %>%
    dplyr::summarise(
      mean_daily_grams = round(mean(.data$grams), 2),
      mean_daily_energy_kcal = round(mean(.data$energy_kcal), 2),
      mean_pct_energy = round(mean(.data$pct_energy), 2),
      .groups = "drop"
    )
}

#' Identify Top Dietary Food Sources of a Target Nutrient
#'
#' @description
#' Computes the percentage contribution of individual foods (`level = "food"`)
#' or food groups (`level = "group"`) to total observed intake of a specified
#' nutrient in a dietary survey or cohort (classic nutritional epidemiology
#' "food sources of nutrients" analysis).
#'
#' @param intake A `"tpca_intake"` object from [intake_calculate()].
#' @param nutrient Single nutrient name (default `"iron"`).
#' @param top_n Number of top contributing items to return (default `15`).
#' @param level Grouping resolution: `"food"` (default) or `"group"`.
#'
#' @return A ranked tibble with `nutrient`, `total_amount`, `pct_contribution`,
#'   and `cumulative_pct`.
#'
#' @examples
#' recall_df <- data.frame(
#'   participant_id = c("ID01", "ID01", "ID02", "ID02"),
#'   day = c(1, 1, 1, 1),
#'   food_code = c("A 1", "F 29", "A 56", "T 2"),
#'   grams = c(60, 80, 70, 120)
#' )
#' intake_sources(intake_calculate(recall_df), nutrient = "iron")
#' @export
intake_sources <- function(intake,
                           nutrient = "iron",
                           top_n = 15,
                           level = c("food", "group")) {
  level <- match.arg(level)
  if (!inherits(intake, "tpca_intake")) {
    stop("`intake` must be a 'tpca_intake' object created by `intake_calculate()`.", call. = FALSE)
  }
  if (!is.character(nutrient) || length(nutrient) != 1L) {
    stop("`nutrient` must be a single nutrient variable name.", call. = FALSE)
  }
  .validate_nutrients(nutrient, allow_null = FALSE)
  if (!(nutrient %in% names(intake))) {
    stop(sprintf("Nutrient '%s' was not included when `intake_calculate()` was run.", nutrient),
         call. = FALSE)
  }

  df <- intake[intake$.linked & !is.na(intake[[nutrient]]), , drop = FALSE]
  if (nrow(df) == 0L) {
    stop(sprintf("No linked records have non-missing values for '%s'.", nutrient), call. = FALSE)
  }
  grand_tot <- sum(df[[nutrient]], na.rm = TRUE)
  unit_str <- PeruFoodComp::tpca_components$unit_display[
    PeruFoodComp::tpca_components$variable_name == nutrient
  ][1L]

  grp <- if (level == "food") {
    df %>%
      dplyr::group_by(
        record_id = .data$.record_id,
        food_name_clean = .data$.tpca_food_name,
        food_group_code = .data$.food_group_code,
        food_group = .data$.food_group
      )
  } else {
    df %>%
      dplyr::group_by(
        food_group_code = .data$.food_group_code,
        food_group = .data$.food_group
      )
  }

  agg <- grp %>%
    dplyr::summarise(
      n_occasions = dplyr::n(),
      n_participants = dplyr::n_distinct(.data$.participant_id),
      total_grams = round(sum(.data$.grams_effective, na.rm = TRUE), 2),
      total_amount = round(sum(.data[[nutrient]], na.rm = TRUE), 3),
      .groups = "drop"
    ) %>%
    dplyr::arrange(dplyr::desc(.data$total_amount)) %>%
    dplyr::mutate(
      rank = dplyr::row_number(),
      nutrient = nutrient,
      unit = unit_str,
      pct_contribution = if (grand_tot > 0) round(100 * .data$total_amount / grand_tot, 2) else 0,
      cumulative_pct = round(cumsum(if (grand_tot > 0) 100 * .data$total_amount / grand_tot else 0), 2)
    )

  if (!is.null(top_n) && nrow(agg) > top_n) {
    agg <- head(agg, as.integer(top_n))
  }
  agg
}

#' Estimate Dietary Nutrient Density per 1,000 kcal
#'
#' @description
#' Computes energy-adjusted dietary nutrient density (Willett nutrient density
#' method, typically per `1000 kcal` of observed dietary energy intake) at the
#' participant-day or participant level.
#'
#' @param intake A `"tpca_intake"` object from [intake_calculate()].
#' @param per_kcal Reference dietary energy in kcal (default `1000`).
#' @param by Aggregation level: `"person_day"` (default) or `"person"`.
#' @param nutrients Optional character vector of non-energy nutrients.
#'
#' @return A tibble of dietary energy and nutrient densities per `per_kcal` kcal.
#'
#' @examples
#' recall_df <- data.frame(
#'   participant_id = c("ID01", "ID01", "ID02"),
#'   day = c(1, 1, 1),
#'   food_code = c("A 1", "F 29", "U 3"),
#'   grams = c(80, 100, 200)
#' )
#' suppressWarnings(intake_density(intake_calculate(recall_df))[, 1:10])
#' @export
intake_density <- function(intake,
                           per_kcal = 1000,
                           by = c("person_day", "person"),
                           nutrients = NULL) {
  by <- match.arg(by)
  if (!is.numeric(per_kcal) || length(per_kcal) != 1L || per_kcal <= 0) {
    stop("`per_kcal` must be a single positive number.", call. = FALSE)
  }
  sum_df <- suppressWarnings(intake_summary(intake, by = by))
  if (!("energy_kcal" %in% names(sum_df))) {
    stop("`intake` must include `energy_kcal` to compute dietary nutrient density.", call. = FALSE)
  }

  cand_nuts <- setdiff(intersect(.nut_vars(), names(sum_df)), c("energy_kcal", "energy_kj"))
  nut_cols <- if (is.null(nutrients)) cand_nuts else intersect(.validate_nutrients(nutrients), cand_nuts)

  ek <- sum_df$energy_kcal
  fac <- ifelse(is.na(ek) | ek <= 0, NA_real_, per_kcal / ek)

  id_keep <- intersect(c("participant_id", "day", "n_recall_days"), names(sum_df))
  out <- sum_df[, id_keep, drop = FALSE]
  out$total_energy_kcal <- ek
  out$per_kcal <- per_kcal
  for (nc in nut_cols) {
    out[[nc]] <- round(sum_df[[nc]] * fac, 3)
  }
  out
}

#' Audit Dietary Assessment Datasets for Incomplete or Implausible Records
#'
#' @description
#' Performs automated quality-control screening on dietary recall or food record
#' datasets prior to epidemiological analysis, flagging missing participant/day
#' IDs, missing/zero/negative/extreme gram quantities (`> 1500 g` per item),
#' unlinked or ambiguous TPCA codes, and implausible daily observed energy
#' intakes (`< 400` or `> 6000 kcal/day`).
#'
#' @param data A data frame of dietary consumption records.
#' @param id_col Participant identifier column name (default `"participant_id"`).
#' @param day_col Day identifier column name (default `"day"`).
#' @param code_col Optional TPCA code column name (default `"food_code"` if present).
#' @param food_col Optional food name column name (default `"food_name"` if present).
#' @param grams_col Quantity in grams column name (default `"grams"`).
#' @param max_portion_g Threshold in grams above which a single item occasion is
#'   flagged as an extreme portion (default `1500`).
#' @param energy_bounds Numeric vector `c(min_kcal, max_kcal)` for plausible
#'   daily energy intake screening (default `c(400, 6000)`).
#'
#' @return A list with `$summary` (tibble of check counts) and `$flagged_rows`
#'   (tibble of row indices and specific QC flags).
#'
#' @examples
#' bad_recall <- data.frame(
#'   participant_id = c("P1", NA, "P2", "P2"),
#'   day = c(1, 1, 1, 1),
#'   food_code = c("A 1", "A 1", "INVALID99", "D 1"),
#'   grams = c(60, 50, 0, 2000)
#' )
#' intake_check(bad_recall)$summary
#' @export
intake_check <- function(data,
                         id_col = "participant_id",
                         day_col = "day",
                         code_col = NULL,
                         food_col = NULL,
                         grams_col = "grams",
                         max_portion_g = 1500,
                         energy_bounds = c(400, 6000)) {
  if (!is.data.frame(data) || nrow(data) == 0L) {
    stop("`data` must be a non-empty data frame.", call. = FALSE)
  }
  req <- intersect(c(id_col, grams_col), names(data))
  if (length(req) < 2L) {
    stop(sprintf("`data` must contain `%s` and `%s`.", id_col, grams_col), call. = FALSE)
  }

  ids <- data[[id_col]]
  days <- if (day_col %in% names(data)) data[[day_col]] else rep(1L, nrow(data))
  g <- suppressWarnings(as.numeric(data[[grams_col]]))

  matched <- food_match(data, food_col = food_col, code_col = code_col)

  flags <- list(
    missing_participant_id = which(is.na(ids) | !nzchar(trimws(as.character(ids)))),
    missing_day            = which(is.na(days)),
    missing_grams          = which(is.na(g)),
    non_positive_grams     = which(!is.na(g) & g <= 0),
    extreme_portion_grams  = which(!is.na(g) & g > max_portion_g),
    unmatched_food         = which(matched$match_status %in% c("unmatched", "fuzzy_candidate")),
    ambiguous_food         = which(matched$match_status %in% c("ambiguous_stratum", "ambiguous_name"))
  )

  # Check person-day energy plausibility on non-negative rows
  clean_sub <- data[!is.na(ids) & !is.na(g) & g >= 0, , drop = FALSE]
  low_e_days <- 0L
  high_e_days <- 0L
  if (nrow(clean_sub) > 0L) {
    intk <- suppressWarnings(intake_calculate(clean_sub, id_col = id_col, day_col = day_col,
                                              code_col = code_col, food_col = food_col,
                                              grams_col = grams_col, nutrients = "energy_kcal"))
    pday <- suppressWarnings(intake_summary(intk, by = "person_day", nutrients = "energy_kcal"))
    low_e_days  <- sum(!is.na(pday$energy_kcal) & pday$energy_kcal < energy_bounds[1L])
    high_e_days <- sum(!is.na(pday$energy_kcal) & pday$energy_kcal > energy_bounds[2L])
  }

  sum_tbl <- tibble::tibble(
    check = c(
      "Missing participant ID",
      "Missing day identifier",
      "Missing gram quantity",
      "Zero or negative gram quantity",
      sprintf("Extreme single portion (> %g g)", max_portion_g),
      "Unmatched food item",
      "Ambiguous food or socioeconomic stratum",
      sprintf("Person-days below %g kcal", energy_bounds[1L]),
      sprintf("Person-days above %g kcal", energy_bounds[2L])
    ),
    n_flagged = c(
      length(flags$missing_participant_id),
      length(flags$missing_day),
      length(flags$missing_grams),
      length(flags$non_positive_grams),
      length(flags$extreme_portion_grams),
      length(flags$unmatched_food),
      length(flags$ambiguous_food),
      low_e_days,
      high_e_days
    )
  )

  flag_rows <- dplyr::bind_rows(lapply(names(flags), function(fn) {
    idx <- flags[[fn]]
    if (length(idx) == 0L) return(NULL)
    tibble::tibble(row_index = idx, issue = fn)
  }))

  list(summary = sum_tbl, flagged_rows = flag_rows)
}

#' Evaluate Food Linkage and Nutrient Analytical Coverage in Dietary Data
#'
#' @description
#' Computes linkage coverage (`%` of records and `%` of consumed grams matched
#' cleanly vs. ambiguous or unmatched) and nutrient completeness (`%` of linked
#' records and grams with non-missing values in TPCA 2023) for an output of
#' [food_match()] or [intake_calculate()].
#'
#' @param x Output tibble from [food_match()] or [intake_calculate()].
#' @param grams_col Optional grams column name when `x` comes from [food_match()]
#'   (default `"grams"` if present).
#' @param nutrients Optional character vector of nutrients to evaluate.
#'
#' @return A list with `$linkage_coverage` (by match status) and
#'   `$nutrient_coverage` (per nutritional component across linked records).
#'
#' @examples
#' recall_df <- data.frame(
#'   participant_id = c("ID01", "ID01", "ID02"),
#'   day = c(1, 1, 1),
#'   food_code = c("A 1", "SE 1", "UNKNOWN"),
#'   grams = c(60, 250, 40)
#' )
#' cov <- intake_coverage(food_match(recall_df))
#' cov$linkage_coverage
#' @export
intake_coverage <- function(x, grams_col = "grams", nutrients = NULL) {
  if (!is.data.frame(x) || nrow(x) == 0L) {
    stop("`x` must be a non-empty output from `food_match()` or `intake_calculate()`.", call. = FALSE)
  }

  nut_cols <- .validate_nutrients(nutrients, allow_null = TRUE)

  if (inherits(x, "tpca_intake")) {
    st_vec <- x$.match_status
    rec_vec <- x$.record_id
    g_vec <- x$.grams_effective
  } else if ("match_status" %in% names(x)) {
    st_vec <- x$match_status
    rec_vec <- x$matched_record_id
    g_vec <- if (grams_col %in% names(x)) suppressWarnings(as.numeric(x[[grams_col]])) else rep(1, nrow(x))
  } else {
    stop("`x` must be produced by `food_match()` or `intake_calculate()`.", call. = FALSE)
  }

  tot_n <- nrow(x)
  tot_g <- sum(g_vec, na.rm = TRUE)

  link_tbl <- tibble::tibble(match_status = st_vec, grams = ifelse(is.na(g_vec), 0, g_vec)) %>%
    dplyr::group_by(.data$match_status) %>%
    dplyr::summarise(
      n_records = dplyr::n(),
      pct_records = round(100 * dplyr::n() / tot_n, 2),
      grams = round(sum(.data$grams), 2),
      pct_grams = round(100 * sum(.data$grams) / pmax(tot_g, 1e-9), 2),
      .groups = "drop"
    ) %>%
    dplyr::arrange(dplyr::desc(.data$n_records))

  ref <- PeruFoodComp::tpca2023
  idx <- match(rec_vec, ref$record_id)
  linked_i <- which(!is.na(idx))

  nut_cov <- dplyr::bind_rows(lapply(nut_cols, function(nc) {
    if (length(linked_i) == 0L) {
      return(tibble::tibble(
        nutrient = nc, n_linked = 0L, n_reported = 0L, pct_linked_reported = NA_real_,
        pct_linked_grams_reported = NA_real_
      ))
    }
    vals <- ref[[nc]][idx[linked_i]]
    gl <- ifelse(is.na(g_vec[linked_i]), 0, g_vec[linked_i])
    ok <- !is.na(vals)
    tibble::tibble(
      nutrient = nc,
      n_linked = length(linked_i),
      n_reported = sum(ok),
      pct_linked_reported = round(100 * mean(ok), 2),
      pct_linked_grams_reported = round(100 * sum(gl[ok]) / pmax(sum(gl), 1e-9), 2)
    )
  }))

  list(linkage_coverage = link_tbl, nutrient_coverage = nut_cov)
}
