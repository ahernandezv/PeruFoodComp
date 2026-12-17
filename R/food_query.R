#' Retrieve the Validated 2023 Peruvian Food Composition Database
#'
#' @description
#' Returns the validated 2023 Peruvian Food Composition Tables (`tpca2023`),
#' optionally filtered by record type (`"food"` for Groups A--U or
#' `"preparation"` for Group S) and/or food group codes.
#'
#' @param type Character scalar: `"all"` (default, 2,228 records), `"food"`
#'   (1,125 individual foods in Groups A--U), or `"preparation"` (1,103
#'   prepared food records across 567 unique codes in Group S).
#' @param groups Optional character vector of food group codes (e.g.,
#'   `c("A", "T", "U")`) or Spanish/English group names.
#'
#' @return A tibble of food composition values expressed per 100 g of edible
#'   portion (Groups A--U) or 100 g of preparation (Group S). Missing values
#'   are represented as `NA` and true zeros/traces as `0`.
#'
#' @details
#' All nutritional values correspond verbatim to the *Tablas Peruanas de
#' Composicion de Alimentos 2023* (11th digital edition, March 2025;
#' INS/MINSA/CENAN).
#'
#' @references
#' Reyes Garcia, M. M., Gomez Sanchez Prieto, V. I., & Espinoza Barrientos, C. M.
#' (2023). *Tablas peruanas de composicion de alimentos* (11a ed. digital).
#' Lima: Ministerio de Salud, Instituto Nacional de Salud. ISBN 978-612-310-178-7.
#'
#' @examples
#' all_items <- food_data()
#' nrow(all_items)
#'
#' tubers <- food_data(type = "food", groups = "U")
#' head(tubers[, c("food_code", "food_name_clean", "energy_kcal", "carbohydrate_total")])
#' @export
food_data <- function(type = c("all", "food", "preparation"), groups = NULL) {
  type <- match.arg(type)
  df <- PeruFoodComp::tpca2023

  if (type != "all") {
    df <- df[df$record_type == type, , drop = FALSE]
  }

  if (!is.null(groups)) {
    if (!is.character(groups) || length(groups) == 0L) {
      stop("`groups` must be a non-empty character vector of group codes or names.", call. = FALSE)
    }
    grp_tbl <- PeruFoodComp::tpca_groups
    g_norm <- .normalize_text(groups)
    matched_codes <- character(0)
    for (g in seq_along(groups)) {
      gc <- toupper(trimws(groups[g]))
      if (gc %in% grp_tbl$food_group_code) {
        matched_codes <- c(matched_codes, gc)
      } else {
        hit <- grp_tbl$food_group_code[
          grepl(g_norm[g], .normalize_text(grp_tbl$food_group), fixed = TRUE) |
            grepl(g_norm[g], .normalize_text(grp_tbl$food_group_en), fixed = TRUE)
        ]
        if (length(hit) == 0L) {
          stop(
            sprintf("Unknown food group '%s'. Valid group codes: %s",
                    groups[g], paste(grp_tbl$food_group_code, collapse = ", ")),
            call. = FALSE
          )
        }
        matched_codes <- c(matched_codes, hit)
      }
    }
    df <- df[df$food_group_code %in% unique(matched_codes), , drop = FALSE]
  }

  attr(df, "tpca_source") <- .tpca_caption("en")
  df
}

#' Search Peruvian Foods and Preparations by Name
#'
#' @description
#' Searches the 2023 Peruvian Food Composition Tables using case-insensitive,
#' accent/tilde-insensitive token matching, with optional approximate (fuzzy)
#' matching for typographical variations. Candidate matches are always returned
#' transparently without silently selecting ambiguous items.
#'
#' @param query Non-empty character string to search for (e.g., `"quinua"`,
#'   `"kiwicha"`, `"aji charapita"`, `"sangrecita"`).
#' @param type Record filter: `"all"` (default), `"food"`, or `"preparation"`.
#' @param groups Optional character vector of food group codes (`"A"`--`"U"`, `"S"`).
#' @param fuzzy Logical; if `TRUE`, appends approximate matches (via normalized
#'   Levenshtein similarity) when exact/substring matches are few or when
#'   spelling variants exist. Default is `FALSE`.
#' @param max_distance Numeric in `(0, 0.5]`; maximum relative generalized
#'   edit distance for `fuzzy = TRUE`. Default is `0.2`.
#' @param limit Positive integer; maximum number of records returned (`NULL`
#'   for all matches). Default is `100`.
#'
#' @return A tibble of matching records from [tpca2023] with two additional
#'   diagnostic columns placed after `food_name_clean`: `match_type`
#'   (`"exact"`, `"prefix"`, `"token"`, or `"fuzzy"`) and `match_score`
#'   (numeric in `[0, 1]`, where `1` indicates an exact normalized match).
#'
#' @details
#' Spanish diacritics (acute accents on vowels, `n` with tilde, and `u` with
#' diaeresis) and upper/lower case are normalized symmetrically
#' on both query and target names while preserving the official Spanish food
#' names in the returned tibble.
#'
#' @references
#' Reyes Garcia et al. (2023). *Tablas peruanas de composicion de alimentos*.
#' INS/MINSA/CENAN.
#'
#' @examples
#' food_search("kiwicha")[, c("food_code", "food_name_clean", "match_type", "energy_kcal")]
#' food_search("aji charapita")[, c("food_code", "food_name_clean", "vitamin_c")]
#' food_search("quinua", groups = "A", limit = 5)[, c("food_code", "food_name_clean")]
#' @export
food_search <- function(query,
                        type = c("all", "food", "preparation"),
                        groups = NULL,
                        fuzzy = FALSE,
                        max_distance = 0.2,
                        limit = 100) {
  if (!is.character(query) || length(query) != 1L || is.na(query) || !nzchar(trimws(query))) {
    stop("`query` must be a single non-empty character string.", call. = FALSE)
  }
  if (!is.numeric(max_distance) || length(max_distance) != 1L || max_distance <= 0 || max_distance > 0.5) {
    stop("`max_distance` must be a number in (0, 0.5].", call. = FALSE)
  }
  if (!is.null(limit) && (!is.numeric(limit) || length(limit) != 1L || limit < 1)) {
    stop("`limit` must be a positive integer or NULL.", call. = FALSE)
  }

  df <- food_data(type = type, groups = groups)
  q_norm <- .normalize_text(query)
  tokens <- strsplit(q_norm, " ", fixed = TRUE)[[1L]]
  tokens <- tokens[nzchar(tokens)]

  target_norm <- .normalize_text(df$food_name_clean)
  code_norm <- tolower(df$food_code_norm)
  q_code <- tolower(gsub("\\s+", "", trimws(query)))

  is_exact <- (target_norm == q_norm) | (code_norm == q_code)
  is_prefix <- !is_exact & startsWith(target_norm, q_norm)
  is_substr <- !is_exact & !is_prefix & grepl(q_norm, target_norm, fixed = TRUE)

  # Multi-token AND match (e.g. "papa amarilla" matches "Papa amarilla, sin cascara")
  is_token <- rep(TRUE, nrow(df))
  for (tk in tokens) {
    is_token <- is_token & grepl(tk, target_norm, fixed = TRUE)
  }
  is_token <- is_token & !is_exact & !is_prefix & !is_substr

  hit_mask <- is_exact | is_prefix | is_substr | is_token
  m_type <- rep(NA_character_, nrow(df))
  m_score <- rep(NA_real_, nrow(df))

  m_type[is_exact]  <- "exact";  m_score[is_exact]  <- 1.00
  m_type[is_prefix] <- "prefix"; m_score[is_prefix] <- 0.95
  m_type[is_substr] <- "token";  m_score[is_substr] <- 0.90
  m_type[is_token]  <- "token";  m_score[is_token]  <- 0.85

  if (isTRUE(fuzzy)) {
    rem_idx <- which(!hit_mask)
    if (length(rem_idx) > 0L) {
      d_best <- .fuzzy_distance(q_norm, target_norm[rem_idx])
      f_keep <- which(d_best <= max_distance)
      if (length(f_keep) > 0L) {
        orig_i <- rem_idx[f_keep]
        hit_mask[orig_i] <- TRUE
        m_type[orig_i] <- "fuzzy"
        m_score[orig_i] <- round(1 - d_best[f_keep], 3)
      }
    }
  }

  out <- df[hit_mask, , drop = FALSE]
  out$match_type <- m_type[hit_mask]
  out$match_score <- m_score[hit_mask]

  if (nrow(out) > 0L) {
    out <- out[order(-out$match_score, nchar(out$food_name_clean), out$record_id), , drop = FALSE]
    if (!is.null(limit) && nrow(out) > limit) {
      out <- out[seq_len(as.integer(limit)), , drop = FALSE]
    }
  }

  # Place match_type and match_score right after food_name_clean
  cols_front <- c("record_id", "food_code", "food_code_norm", "food_name", "food_name_clean",
                  "match_type", "match_score")
  out <- out[, c(cols_front, setdiff(names(out), cols_front)), drop = FALSE]
  out
}

#' Consult Peruvian Foods or Preparations by Official TPCA Code
#'
#' @description
#' Retrieves records from [tpca2023] matching one or more official TPCA codes
#' (e.g., `"A 1"`, `"A1"`, `"F 83"`, `"SE 1"`) or unique `record_id` keys
#' (e.g., `"SE1_A"`). Codes are matched case-insensitively and ignoring
#' internal spaces or leading zeros.
#'
#' @param code Non-empty character vector of TPCA food/preparation codes or
#'   `record_id` values.
#' @param stratum Optional character vector of socioeconomic strata (`"A"`--`"E"`)
#'   when querying Group S preparations. If `NULL`, all available strata for a
#'   matched Group S preparation code are returned with an informative message.
#'
#' @return A tibble of matching rows from [tpca2023].
#'
#' @references
#' Reyes Garcia et al. (2023). *Tablas peruanas de composicion de alimentos*.
#' INS/MINSA/CENAN.
#'
#' @examples
#' food_get("A 1")[, c("food_code", "food_name_clean", "energy_kcal", "protein")]
#' food_get(c("A56", "T61", "U54"))[, c("food_code", "food_name_clean", "iron")]
#' food_get("SE 1", stratum = "A")[, c("record_id", "food_name_clean", "stratum", "energy_kcal")]
#' @export
food_get <- function(code, stratum = NULL) {
  if (!is.character(code) || length(code) == 0L || any(is.na(code))) {
    stop("`code` must be a non-empty character vector without NA values.", call. = FALSE)
  }
  df <- PeruFoodComp::tpca2023
  norm_c <- .normalize_code(code)

  res_list <- vector("list", length(norm_c))
  for (i in seq_along(norm_c)) {
    ci <- norm_c[i]
    if (is.na(ci)) {
      stop("`code` cannot contain empty strings.", call. = FALSE)
    }
    hit <- df[df$record_id == ci | df$food_code_norm == ci, , drop = FALSE]
    if (nrow(hit) == 0L) {
      stop(sprintf("TPCA code '%s' was not found in `tpca2023`.", code[i]), call. = FALSE)
    }
    if (!is.null(stratum)) {
      st_vec <- toupper(trimws(as.character(stratum)))
      hit <- hit[!is.na(hit$stratum) & hit$stratum %in% st_vec, , drop = FALSE]
      if (nrow(hit) == 0L) {
        stop(sprintf("No records found for code '%s' in stratum %s.",
                     code[i], paste(st_vec, collapse = ", ")), call. = FALSE)
      }
    } else if (nrow(hit) > 1L) {
      message(sprintf(
        "Note: Code '%s' (%s) spans %d socioeconomic strata (%s); returning all strata.",
        hit$food_code[1L], hit$food_name_clean[1L], nrow(hit),
        paste(hit$stratum, collapse = ", ")
      ))
    }
    res_list[[i]] <- hit
  }
  dplyr::bind_rows(res_list)
}

#' Consult TPCA 2023 Food Groups
#'
#' @description
#' Returns the official food group classification, bilingual descriptions,
#' validated unique code counts, record counts, and PDF page ranges from
#' Table 1 (page 5) of the 2023 Peruvian Food Composition Tables.
#'
#' @param include_preparations Logical; if `TRUE` (default), includes Group S
#'   (*Alimentos preparados*, 567 unique codes / 1,103 rows) alongside the 14
#'   individual food groups (A--U, 1,125 foods).
#'
#' @return A tibble with one row per food group.
#'
#' @examples
#' food_groups()
#' food_groups(include_preparations = FALSE)
#' @export
food_groups <- function(include_preparations = TRUE) {
  out <- PeruFoodComp::tpca_groups
  if (!isTRUE(include_preparations)) {
    out <- out[out$record_type == "food", , drop = FALSE]
  }
  out
}

#' Filter Peruvian Foods by Nutritional Characteristics
#'
#' @description
#' Filters [tpca2023] by user-specified tidy nutritional expressions (e.g.,
#' `iron >= 5, protein >= 15`) and/or a named list of `[min, max]` range
#' constraints.
#'
#' @param ... Tidy logical filter expressions evaluated on [tpca2023] columns
#'   (e.g., `protein >= 12`, `iron >= 4`, `sodium <= 100`).
#' @param constraints Optional named list mapping nutrient names to numeric
#'   vectors of length 2 `c(min, max)` (use `-Inf` or `Inf` for one-sided bounds).
#' @param type Record type: `"all"` (default), `"food"`, or `"preparation"`.
#' @param groups Optional character vector of food group codes.
#'
#' @return A filtered tibble of records from [tpca2023].
#'
#' @examples
#' high_iron <- food_filter(iron >= 10, protein >= 15, type = "food")
#' high_iron[, c("food_code", "food_name_clean", "protein", "iron")]
#'
#' low_na <- food_filter(constraints = list(potassium = c(500, Inf), sodium = c(0, 30)),
#'                       groups = c("A", "T", "U"))
#' head(low_na[, c("food_code", "food_name_clean", "potassium", "sodium")])
#' @export
food_filter <- function(...,
                        constraints = NULL,
                        type = c("all", "food", "preparation"),
                        groups = NULL) {
  df <- food_data(type = type, groups = groups)
  dots <- rlang::enquos(...)
  if (length(dots) > 0L) {
    df <- dplyr::filter(df, !!!dots)
  }
  if (!is.null(constraints)) {
    if (!is.list(constraints) || is.null(names(constraints))) {
      stop("`constraints` must be a named list of numeric c(min, max) bounds.", call. = FALSE)
    }
    .validate_nutrients(names(constraints), allow_null = FALSE)
    for (nm in names(constraints)) {
      rng <- constraints[[nm]]
      if (!is.numeric(rng) || length(rng) != 2L || rng[1L] > rng[2L]) {
        stop(sprintf("Constraint for '%s' must be numeric c(min, max) with min <= max.", nm),
             call. = FALSE)
      }
      v <- df[[nm]]
      keep <- !is.na(v) & v >= rng[1L] & v <= rng[2L]
      df <- df[keep, , drop = FALSE]
    }
  }
  df
}

#' Consult Prepared Foods and Dishes (Group S)
#'
#' @description
#' Queries Group S (*Alimentos preparados*) from the 2023 Peruvian Food
#' Composition Tables, returning either the 567-item preparation catalog
#' ([tpca_preparations]) or the 1,103 stratified nutritional records from
#' [tpca2023].
#'
#' @param subgroup Optional character vector filtering Group S subgroups by code
#'   (`"SE"`, `"SS"`, `"SR"`, `"SB"`, `"SP"`) or Spanish name (`"Entradas"`,
#'   `"Segundos"`, `"Refrescos"`, `"Bebidas para desayuno"`, `"Postres"`).
#' @param stratum Optional socioeconomic stratum filter (`"A"`--`"E"`). When
#'   supplied with `detail = "catalog"`, keeps preparations that include at
#'   least one of the requested strata.
#' @param detail Either `"catalog"` (default, 567 unique preparation codes) or
#'   `"records"` (1,103 full nutritional rows across strata).
#'
#' @return A tibble of prepared foods.
#'
#' @examples
#' head(food_preparations(subgroup = "SE"))
#' head(food_preparations(subgroup = "SP", stratum = "A", detail = "records")[, 1:13])
#' @export
food_preparations <- function(subgroup = NULL,
                              stratum = NULL,
                              detail = c("catalog", "records")) {
  detail <- match.arg(detail)
  df <- if (detail == "catalog") {
    PeruFoodComp::tpca_preparations
  } else {
    PeruFoodComp::tpca2023[PeruFoodComp::tpca2023$record_type == "preparation", , drop = FALSE]
  }

  if (!is.null(subgroup)) {
    sg_norm <- .normalize_text(subgroup)
    sg_up <- toupper(trimws(subgroup))
    keep <- (df$subgroup_code %in% sg_up) | (.normalize_text(df$subgroup) %in% sg_norm)
    if (!any(keep)) {
      stop("Unknown Group S `subgroup`. Valid codes: SE, SS, SR, SB, SP.", call. = FALSE)
    }
    df <- df[keep, , drop = FALSE]
  }

  if (!is.null(stratum)) {
    st_up <- toupper(trimws(as.character(stratum)))
    bad_st <- setdiff(st_up, c("A", "B", "C", "D", "E"))
    if (length(bad_st) > 0L) {
      stop("`stratum` values must be among 'A', 'B', 'C', 'D', 'E'.", call. = FALSE)
    }
    if (detail == "records") {
      df <- df[!is.na(df$stratum) & df$stratum %in% st_up, , drop = FALSE]
    } else {
      keep_st <- vapply(df$strata_available, function(s) {
        if (is.na(s)) return(FALSE)
        any(trimws(strsplit(s, ",")[[1L]]) %in% st_up)
      }, logical(1L))
      df <- df[keep_st, , drop = FALSE]
    }
  }

  df
}

#' Obtain Nutritional Component Metadata and FAO/INFOODS Definitions
#'
#' @description
#' Returns technical definitions, units, decimal precision, FAO/INFOODS
#' tagnames, analytical methods, special value conventions, and completeness
#' rates for the 22 nutritional components in [tpca2023].
#'
#' @param nutrient Optional character vector of standardized English variable
#'   names (e.g., `"iron"`, `"folate"`), FAO/INFOODS tagnames (e.g., `"FE"`,
#'   `"CHOCDF"`), or Spanish names.
#' @param category Optional category filter: `"Energy"`, `"Macronutrients"`,
#'   `"Minerals"`, or `"Vitamins"`.
#'
#' @return A tibble subset of [tpca_components].
#'
#' @examples
#' nutrient_info(c("energy_kcal", "iron", "vitamin_a"))[, 1:9]
#' cols <- c("variable_name", "spanish_name", "unit", "infoods_tagname")
#' nutrient_info(category = "Minerals")[, cols]
#' @export
nutrient_info <- function(nutrient = NULL, category = NULL) {
  df <- PeruFoodComp::tpca_components
  if (!is.null(category)) {
    cat_norm <- tolower(trimws(category))
    keep_c <- tolower(df$nutrient_group) %in% cat_norm |
      .normalize_text(df$nutrient_group_es) %in% .normalize_text(category)
    if (!any(keep_c)) {
      stop("Unknown `category`. Valid categories: Energy, Macronutrients, Minerals, Vitamins.", call. = FALSE)
    }
    df <- df[keep_c, , drop = FALSE]
  }
  if (!is.null(nutrient)) {
    n_norm <- .normalize_text(nutrient)
    n_up <- gsub("[<>]", "", toupper(trimws(nutrient)))
    keep_n <- (df$variable_name %in% nutrient) |
      (toupper(df$infoods_tagname) %in% n_up) |
      (.normalize_text(df$spanish_name) %in% n_norm) |
      (.normalize_text(df$english_name) %in% n_norm)
    if (!any(keep_n)) {
      stop(sprintf("No nutritional component matched '%s'.", paste(nutrient, collapse = ", ")),
           call. = FALSE)
    }
    df <- df[keep_n, , drop = FALSE]
  }
  df
}

#' Consult Source Bibliographic and Package Attribution Metadata
#'
#' @description
#' Retrieves verified metadata on the 2023 Peruvian Food Composition Tables
#' (authors, institutions, ISBN, legal deposit, copyright, reproduction
#' authorization, SHA-256 checksums, record counts) and software attribution.
#'
#' @param section Optional character scalar naming a specific metadata element
#'   (e.g., `"authors"`, `"institutions"`, `"isbn"`, `"record_counts"`,
#'   `"package_attribution"`). If `NULL` (default), returns the full list.
#'
#' @return A named list (or selected element) from [tpca_metadata].
#'
#' @examples
#' food_metadata("authors")
#' food_metadata("isbn")
#' @export
food_metadata <- function(section = NULL) {
  md <- PeruFoodComp::tpca_metadata
  if (is.null(section)) return(md)
  if (!is.character(section) || length(section) != 1L || !(section %in% names(md))) {
    stop(
      sprintf("Unknown `section`. Available sections: %s", paste(names(md), collapse = ", ")),
      call. = FALSE
    )
  }
  md[[section]]
}

#' Retrieve Official Bibliographic Citation for the Primary Data and Software
#'
#' @description
#' Returns the official bibliographic reference for the *Tablas Peruanas de
#' Composicion de Alimentos 2023* (INS/MINSA/CENAN), clearly differentiating the
#' intellectual authorship of the primary data from the `PeruFoodComp` R
#' software implementation.
#'
#' @param format Output format: `"both"` (default, formatted APA + software
#'   recommendation), `"apa"`, `"vancouver"`, `"bibtex"`, or `"citation"`
#'   (delegates to `utils::citation("PeruFoodComp")`).
#' @param print Logical; if `TRUE` (default), prints the formatted citation to
#'   the console and returns it invisibly.
#'
#' @return Character string (or `"citation"` object when `format = "citation"`).
#'
#' @examples
#' food_citation("apa")
#' food_citation("bibtex", print = FALSE)
#' @export
food_citation <- function(format = c("both", "apa", "vancouver", "bibtex", "citation"),
                          print = TRUE) {
  format <- match.arg(format)
  md <- PeruFoodComp::tpca_metadata

  if (format == "citation") {
    cit <- utils::citation("PeruFoodComp")
    if (isTRUE(print)) base::print(cit)
    return(invisible(cit))
  }

  out <- switch(
    format,
    apa = md$official_reference_apa,
    vancouver = md$official_reference_vancouver,
    bibtex = paste(
      "@book{ReyesGarcia2023TPCA,",
      "  author    = {Reyes Garc{\\'i}a, Mar{\\'i}a Mercedes and G{\\'o}mez S{\\'a}nchez Prieto, V{\\'i}ctor Iv{\\'a}n and Espinoza Barrientos, Cecilia Mirtha},",
      "  title     = {Tablas peruanas de composici{\\'o}n de alimentos},",
      "  edition   = {11a edici{\\'o}n digital (marzo 2025)},",
      "  year      = {2023},",
      "  publisher = {Ministerio de Salud, Instituto Nacional de Salud, Centro Nacional de Alimentaci{\\'o}n, Nutrici{\\'o}n y Vida Saludable},",
      "  address   = {Lima, Per{\\'u}},",
      "  isbn      = {978-612-310-178-7},",
      "  url       = {https://www.ins.gob.pe}",
      "}",
      "",
      "@manual{HernandezVasquez2026PeruFoodComp,",
      "  author    = {Hern{\\'a}ndez-V{\\'a}squez, Akram},",
      "  title     = {PeruFoodComp: Peruvian Food Composition Data and Analysis Tools},",
      "  year      = {2026},",
      "  note      = {R package version 0.1.0}",
      "}",
      sep = "\n"
    ),
    both = paste(
      "PRIMARY DATA SOURCE (TPCA 2023 - INS/MINSA/CENAN):",
      paste0("  ", md$official_reference_apa),
      "",
      "SOFTWARE IMPLEMENTATION (R Package & PeruFoodComp Explorer):",
      "  Hern\u00e1ndez-V\u00e1squez, A. (2026). PeruFoodComp: Peruvian Food Composition Data and Analysis Tools. R package version 0.1.0.",
      "",
      paste0("INDEPENDENCE NOTICE: ", md$package_attribution$independence_disclaimer_en),
      sep = "\n"
    )
  )

  if (isTRUE(print)) {
    cat(out, "\n")
    return(invisible(out))
  }
  out
}
