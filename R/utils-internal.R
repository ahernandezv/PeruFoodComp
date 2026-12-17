# Internal helper utilities for PeruFoodComp (pure ASCII source with \uXXXX escapes)

.nut_vars <- function() {
  c(
    "energy_kcal", "energy_kj", "water", "protein", "fat",
    "carbohydrate_total", "carbohydrate_available", "fiber", "ash",
    "calcium", "phosphorus", "zinc", "iron", "sodium", "potassium",
    "carotene_equivalents", "vitamin_a", "thiamin", "riboflavin",
    "niacin", "vitamin_c", "folate"
  )
}

.macro_vars <- function() {
  c("water", "protein", "fat", "carbohydrate_total", "carbohydrate_available", "fiber", "ash")
}

.mineral_vars <- function() {
  c("calcium", "phosphorus", "zinc", "iron", "sodium", "potassium")
}

.vitamin_vars <- function() {
  c("carotene_equivalents", "vitamin_a", "thiamin", "riboflavin", "niacin", "vitamin_c", "folate")
}

.normalize_text <- function(x) {
  if (length(x) == 0L) return(character(0))
  out <- as.character(x)
  out <- stringi::stri_trans_general(out, "Latin-ASCII")
  out <- tolower(out)
  out <- gsub("\\*+", "", out)
  out <- gsub("[^a-z0-9]+", " ", out)
  out <- trimws(gsub("\\s+", " ", out))
  out[is.na(x)] <- NA_character_
  out
}

.phonetic_es <- function(x) {
  out <- .normalize_text(x)
  out <- gsub("qu", "k", out)
  out <- gsub("c([ei])", "s\\1", out)
  out <- gsub("z", "s", out)
  out <- gsub("v", "b", out)
  out <- gsub("ll", "y", out)
  out <- gsub("h", "", out)
  out
}

.fuzzy_distance <- function(q_norm, targets_norm) {
  head_noun <- trimws(sub(",.*$", "", targets_norm))
  d_full <- as.numeric(utils::adist(q_norm, targets_norm)) /
    pmax(nchar(q_norm), nchar(targets_norm), 1L)
  d_head <- as.numeric(utils::adist(q_norm, head_noun)) /
    pmax(nchar(q_norm), nchar(head_noun), 1L)

  # Word-level & Spanish phonetic token minimum distance
  q_phon <- .phonetic_es(q_norm)
  q_toks <- strsplit(q_norm, " ", fixed = TRUE)[[1L]]
  q_toks <- q_toks[nzchar(q_toks)]
  q_ptoks <- strsplit(q_phon, " ", fixed = TRUE)[[1L]]
  q_ptoks <- q_ptoks[nzchar(q_ptoks)]

  t_phon <- .phonetic_es(targets_norm)
  d_tok <- vapply(seq_along(targets_norm), function(i) {
    w <- strsplit(targets_norm[i], " ", fixed = TRUE)[[1L]]
    w <- w[nchar(w) >= 3L]
    if (length(w) == 0L || length(q_toks) == 0L) return(1.0)
    wp <- strsplit(t_phon[i], " ", fixed = TRUE)[[1L]]
    wp <- wp[nchar(wp) >= 3L]
    # Average over query tokens of best word match
    per_qt <- vapply(seq_along(q_toks), function(k) {
      qt <- q_toks[k]
      d1 <- min(as.numeric(utils::adist(qt, w)) / pmax(nchar(qt), nchar(w), 1L))
      if (k <= length(q_ptoks) && length(wp) > 0L) {
        qp <- q_ptoks[k]
        # Slight 0.05 offset so phonetic match still classifies as fuzzy (< exact 0)
        d2 <- min(as.numeric(utils::adist(qp, wp)) / pmax(nchar(qp), nchar(wp), 1L)) + 0.04
        min(d1, d2)
      } else {
        d1
      }
    }, numeric(1L))
    mean(per_qt)
  }, numeric(1L))

  pmin(d_full, d_head, d_tok)
}

.normalize_code <- function(x) {
  if (length(x) == 0L) return(character(0))
  out <- toupper(trimws(as.character(x)))
  # Standardize e.g. "a 01" -> "A1", "se 01_a" -> "SE1_A", "SE 1 [A]" -> "SE1_A"
  out <- gsub("\\[([A-E])\\]", "_\\1", out)
  out <- gsub("[-/]+([A-E])$", "_\\1", out)
  out <- gsub("\\s+", "", out)
  out <- sub("^([A-Z]+)0+([1-9][0-9]*(_[A-E])?)$", "\\1\\2", out)
  out[is.na(x) | nchar(out) == 0L] <- NA_character_
  out
}

.validate_nutrients <- function(nutrients, allow_null = TRUE) {
  all_n <- .nut_vars()
  if (is.null(nutrients)) {
    if (allow_null) return(all_n)
    stop("`nutrients` must be a non-empty character vector of nutrient names.", call. = FALSE)
  }
  if (!is.character(nutrients) || length(nutrients) == 0L) {
    stop("`nutrients` must be a non-empty character vector.", call. = FALSE)
  }
  bad <- setdiff(nutrients, all_n)
  if (length(bad) > 0L) {
    stop(
      sprintf(
        "Unknown nutrient(s): %s. Valid nutrients are: %s",
        paste(bad, collapse = ", "),
        paste(all_n, collapse = ", ")
      ),
      call. = FALSE
    )
  }
  unique(nutrients)
}

.tpca_caption <- function(lang = c("en", "es")) {
  lang <- match.arg(lang)
  if (lang == "es") {
    "Fuente: Tablas Peruanas de Composici\u00f3n de Alimentos 2023 (INS/MINSA/CENAN) | Software: PeruFoodComp"
  } else {
    "Source: Peruvian Food Composition Tables 2023 (INS/MINSA/CENAN) | Software: PeruFoodComp"
  }
}

.resolve_single_query <- function(q, df, stratum = NULL, allow_multiple = FALSE,
                                  aggregate_strata = FALSE) {
  if (is.na(q) || !nzchar(trimws(as.character(q)))) {
    stop("Food identifier cannot be empty or NA.", call. = FALSE)
  }
  q_chr <- trimws(as.character(q))
  q_code <- .normalize_code(q_chr)

  # 1. Match record_id directly (e.g. "A1", "SE1_A")
  hit <- df[df$record_id == q_code, , drop = FALSE]
  if (nrow(hit) == 1L) return(hit)

  # 2. Match food_code_norm (e.g. "A 1" -> "A1", "SE 1" -> "SE1")
  hit_code <- df[df$food_code_norm == q_code, , drop = FALSE]
  if (nrow(hit_code) > 0L) {
    if (!is.null(stratum) && !all(is.na(stratum))) {
      st <- toupper(trimws(as.character(stratum[1L])))
      hit_st <- hit_code[!is.na(hit_code$stratum) & hit_code$stratum == st, , drop = FALSE]
      if (nrow(hit_st) == 0L) {
        avail <- paste(hit_code$stratum[!is.na(hit_code$stratum)], collapse = ", ")
        stop(
          sprintf("Code '%s' has no record for stratum '%s'. Available strata: %s.",
                  hit_code$food_code[1L], st, ifelse(nzchar(avail), avail, "none")),
          call. = FALSE
        )
      }
      return(hit_st)
    }
    if (nrow(hit_code) == 1L || allow_multiple) {
      return(hit_code)
    }
    if (aggregate_strata) {
      nut_c <- .nut_vars()
      agg <- hit_code[1L, , drop = FALSE]
      agg$record_id <- paste0(hit_code$food_code_norm[1L], "_MEAN")
      agg$stratum <- "MEAN"
      for (nc in nut_c) {
        vals <- hit_code[[nc]]
        agg[[nc]] <- if (all(is.na(vals))) NA_real_ else mean(vals, na.rm = TRUE)
      }
      warning(
        sprintf(
          "Preparation code '%s' (%s) spans %d socioeconomic strata (%s); averaged across available strata.",
          hit_code$food_code[1L], hit_code$food_name_clean[1L], nrow(hit_code),
          paste(hit_code$stratum, collapse = ", ")
        ),
        call. = FALSE
      )
      return(agg)
    }
    stop(
      sprintf(
        "Ambiguous preparation code '%s' (%s) spans %d socioeconomic strata (%s). Specify `stratum` (e.g. '%s') or use record_id '%s'.",
        hit_code$food_code[1L], hit_code$food_name_clean[1L], nrow(hit_code),
        paste(hit_code$stratum, collapse = ", "),
        hit_code$stratum[1L], hit_code$record_id[1L]
      ),
      call. = FALSE
    )
  }

  # 3. Exact normalized food_name / food_name_clean match
  q_norm <- .normalize_text(q_chr)
  df_norm <- .normalize_text(df$food_name_clean)
  hit_name <- df[!is.na(df_norm) & df_norm == q_norm, , drop = FALSE]

  if (nrow(hit_name) == 1L) return(hit_name)
  if (nrow(hit_name) > 1L) {
    if (!is.null(stratum) && length(unique(hit_name$food_code_norm)) == 1L) {
      st <- toupper(trimws(as.character(stratum[1L])))
      hit_st <- hit_name[!is.na(hit_name$stratum) & hit_name$stratum == st, , drop = FALSE]
      if (nrow(hit_st) == 1L) return(hit_st)
    }
    if (allow_multiple) return(hit_name)
    if (aggregate_strata && length(unique(hit_name$food_code_norm)) == 1L) {
      return(.resolve_single_query(hit_name$food_code_norm[1L], df, aggregate_strata = TRUE))
    }
    cands <- paste(sprintf("%s (%s%s)",
                           hit_name$record_id,
                           hit_name$food_name_clean,
                           ifelse(is.na(hit_name$stratum), "", paste0(", stratum ", hit_name$stratum))),
                   collapse = "; ")
    stop(
      sprintf("Ambiguous food name '%s' matches %d records: %s. Please specify `food_code` / `record_id`.",
              q_chr, nrow(hit_name), cands),
      call. = FALSE
    )
  }

  # 4. Partial match check -> NEVER auto-select; show candidates in informative error
  part_idx <- which(grepl(q_norm, df_norm, fixed = TRUE))
  if (length(part_idx) > 0L) {
    sub_c <- df[head(part_idx, 6L), , drop = FALSE]
    cands <- paste(sprintf("%s: %s", sub_c$record_id, sub_c$food_name_clean), collapse = "; ")
    stop(
      sprintf(
        "Food '%s' did not match an exact code or name (%d partial candidate(s) found, e.g. %s). Use `food_search(\"%s\")` and pass an exact `food_code` or `record_id`.",
        q_chr, length(part_idx), cands, q_chr
      ),
      call. = FALSE
    )
  }

  stop(
    sprintf("Food or code '%s' was not found in TPCA 2023. Use `food_search()` to explore available items.", q_chr),
    call. = FALSE
  )
}

.resolve_foods <- function(food, stratum = NULL, allow_multiple = FALSE,
                           aggregate_strata = FALSE) {
  df <- PeruFoodComp::tpca2023
  if (is.data.frame(food)) {
    req_cols <- intersect(c("record_id", "food_code", .nut_vars()), names(food))
    if (all(c("food_code", "energy_kcal") %in% req_cols)) {
      return(tibble::as_tibble(food))
    }
    stop("Data frame supplied to `food` does not have expected TPCA columns.", call. = FALSE)
  }
  if (!is.character(food) || length(food) == 0L) {
    stop("`food` must be a non-empty character vector of TPCA food codes, record IDs, or exact food names (or a TPCA tibble).", call. = FALSE)
  }
  res <- lapply(seq_along(food), function(i) {
    st_i <- if (is.null(stratum)) NULL else if (length(stratum) == 1L) stratum else stratum[i]
    .resolve_single_query(food[i], df = df, stratum = st_i,
                          allow_multiple = allow_multiple,
                          aggregate_strata = aggregate_strata)
  })
  dplyr::bind_rows(res)
}
