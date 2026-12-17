# Okabe-Ito & extended colorblind-safe palette (15 colors for 15 TPCA groups)
.tpca_palette <- function(n = 8L) {
  pal <- c(
    "#0072B2", "#D55E00", "#009E73", "#CC79A7", "#E69F00",
    "#56B4E9", "#F0E442", "#332288", "#882255", "#44AA99",
    "#117733", "#999933", "#DDCC77", "#AA4499", "#661100"
  )
  if (n <= length(pal)) pal[seq_len(n)] else grDevices::colorRampPalette(pal)(n)
}

.nutrient_label <- function(var_vec, lang = "en") {
  comp <- PeruFoodComp::tpca_components
  idx <- match(var_vec, comp$variable_name)
  nm <- if (lang == "es") comp$spanish_name[idx] else comp$english_name[idx]
  un <- comp$unit_display[idx]
  ifelse(is.na(nm), var_vec, paste0(nm, " (", un, ")"))
}

#' Publication-Ready ggplot2 Theme for PeruFoodComp
#'
#' @description
#' Clean academic `ggplot2` theme with legible typography, subtle reference
#' gridlines, and clear attribution caption formatting.
#'
#' @param base_size Base font size in points (default `11`).
#' @return A `ggplot2` theme object.
#' @examples
#' ggplot2::ggplot(tpca_groups, ggplot2::aes(food_group_code, n_unique_codes)) +
#'   ggplot2::geom_col() +
#'   theme_tpca()
#' @export
theme_tpca <- function(base_size = 11) {
  ggplot2::theme_minimal(base_size = base_size) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(face = "bold", size = base_size + 2, color = "#1B263B"),
      plot.subtitle = ggplot2::element_text(size = base_size, color = "#415A77"),
      plot.caption = ggplot2::element_text(size = base_size - 2.5, color = "#5C677D", hjust = 0),
      axis.title = ggplot2::element_text(face = "bold", color = "#1B263B"),
      axis.text = ggplot2::element_text(color = "#2B2D42"),
      panel.grid.minor = ggplot2::element_blank(),
      strip.text = ggplot2::element_text(face = "bold", color = "#1B263B"),
      legend.position = "bottom",
      legend.title = ggplot2::element_text(face = "bold")
    )
}

#' Plot Nutritional Profile of a Single Peruvian Food
#'
#' @description
#' Creates a faceted horizontal bar chart displaying the macronutrient and
#' micronutrient profile of a food or preparation at a specified edible gram
#' weight, grouped by measurement unit (`g`, `mg`, `ug`) so heterogeneous scales
#' remain visually interpretable.
#'
#' @param food Single TPCA code, `record_id`, or exact Spanish food name.
#' @param nutrients Optional character vector of nutrients to display.
#' @param grams Edible quantity in grams (default `100`).
#' @param stratum Optional socioeconomic stratum (`"A"`--`"E"`) for Group S.
#' @param lang Label language: `"en"` (default) or `"es"`.
#'
#' @return A customizable `ggplot` object.
#'
#' @examples
#' plot_food("A 1", grams = 100)
#' @export
plot_food <- function(food,
                      nutrients = NULL,
                      grams = 100,
                      stratum = NULL,
                      lang = c("en", "es")) {
  lang <- match.arg(lang)
  if (length(food) != 1L) stop("`food` must identify a single item.", call. = FALSE)
  nut_cols <- if (is.null(nutrients)) {
    setdiff(.nut_vars(), c("energy_kcal", "energy_kj"))
  } else {
    .validate_nutrients(nutrients, allow_null = FALSE)
  }

  calc <- food_calculate(food, grams = grams, basis = "grams",
                         nutrients = unique(c("energy_kcal", nut_cols)), stratum = stratum)
  comp <- PeruFoodComp::tpca_components

  long_df <- tidyr::pivot_longer(
    calc,
    cols = dplyr::all_of(nut_cols),
    names_to = "variable_name",
    values_to = "value"
  ) %>%
    dplyr::left_join(comp[, c("variable_name", "spanish_name", "english_name",
                              "nutrient_group", "nutrient_group_es", "unit_display")],
                     by = "variable_name") %>%
    dplyr::filter(!is.na(.data$value)) %>%
    dplyr::mutate(
      label = if (lang == "es") .data$spanish_name else .data$english_name,
      panel = paste0(if (lang == "es") .data$nutrient_group_es else .data$nutrient_group,
                     " [", .data$unit_display, "]")
    )

  ek_txt <- ifelse(is.na(calc$energy_kcal[1L]), "NA", format(round(calc$energy_kcal[1L], 1)))
  sub_txt <- if (lang == "es") {
    sprintf("C\u00f3digo: %s | Cantidad: %g g | Energ\u00eda: %s kcal", calc$food_code[1L], grams, ek_txt)
  } else {
    sprintf("Code: %s | Edible amount: %g g | Energy: %s kcal", calc$food_code[1L], grams, ek_txt)
  }

  ggplot2::ggplot(long_df, ggplot2::aes(x = stats::reorder(.data$label, .data$value),
                                        y = .data$value, fill = .data$nutrient_group)) +
    ggplot2::geom_col(width = 0.72, show.legend = FALSE) +
    ggplot2::coord_flip() +
    ggplot2::facet_wrap(~ panel, scales = "free", ncol = 2) +
    ggplot2::scale_fill_manual(values = .tpca_palette(4L)) +
    ggplot2::labs(
      title = calc$food_name_clean[1L],
      subtitle = sub_txt,
      x = NULL,
      y = if (lang == "es") "Contenido nutricional" else "Nutrient amount",
      caption = .tpca_caption(lang)
    ) +
    theme_tpca()
}

#' Plot Side-by-Side Nutritional Comparison of Multiple Foods
#'
#' @description
#' Generates a faceted grouped bar chart comparing two or more Peruvian foods
#' across selected nutrients on a weight (`"100g"`, `"grams"`) or isoenergetic
#' (`"100kcal"`, `"1000kcal"`) basis.
#'
#' @param foods Character vector of at least 2 TPCA codes, `record_id` keys, or
#'   exact names.
#' @param nutrients Character vector of nutrients to compare.
#' @param basis Comparison basis: `"100g"` (default), `"grams"`, `"100kcal"`, or
#'   `"1000kcal"`.
#' @param grams Edible weight when `basis = "grams"` (default `100`).
#' @param stratum Optional socioeconomic stratum (`"A"`--`"E"`).
#' @param lang Label language: `"en"` (default) or `"es"`.
#'
#' @return A `ggplot` object.
#'
#' @examples
#' plot_compare(c("A 1", "A 56", "A 3"), nutrients = c("protein", "fiber", "iron", "calcium"))
#' @export
plot_compare <- function(foods,
                         nutrients = c("protein", "fat", "carbohydrate_total",
                                       "fiber", "calcium", "iron"),
                         basis = c("100g", "grams", "100kcal", "1000kcal"),
                         grams = 100,
                         stratum = NULL,
                         lang = c("en", "es")) {
  basis <- match.arg(basis)
  lang <- match.arg(lang)
  long_df <- food_compare(foods = foods, nutrients = nutrients, basis = basis,
                          grams = grams, format = "long", stratum = stratum) %>%
    dplyr::mutate(
      food_label = paste0(.data$food_code, " - ",
                          ifelse(nchar(.data$food_name_clean) > 28,
                                 paste0(substr(.data$food_name_clean, 1, 26), "..."),
                                 .data$food_name_clean)),
      nut_label = paste0(if (lang == "es") .data$spanish_name else .data$english_name,
                         " (", .data$unit, ")")
    )

  ggplot2::ggplot(long_df, ggplot2::aes(x = .data$food_label, y = .data$value,
                                        fill = .data$food_label)) +
    ggplot2::geom_col(width = 0.7) +
    ggplot2::coord_flip() +
    ggplot2::facet_wrap(~ nut_label, scales = "free_x") +
    ggplot2::scale_fill_manual(values = .tpca_palette(length(unique(long_df$food_label)))) +
    ggplot2::labs(
      title = if (lang == "es") "Comparaci\u00f3n nutricional de alimentos" else "Nutritional Food Comparison",
      subtitle = sprintf("Basis: %s", long_df$basis[1L]),
      x = NULL,
      y = if (lang == "es") "Valor" else "Amount",
      fill = if (lang == "es") "Alimento" else "Food",
      caption = .tpca_caption(lang)
    ) +
    theme_tpca() +
    ggplot2::theme(legend.position = "none")
}

#' Plot Top- or Bottom-Ranked Peruvian Foods for a Target Nutrient
#'
#' @description
#' Renders a horizontal Cleveland/bar ranking chart of the highest (or lowest)
#' Peruvian food sources of a specified nutrient, color-coded by TPCA food group.
#'
#' @inheritParams food_rank
#' @param n Number of foods to display (default `15`).
#' @param lang Label language: `"en"` (default) or `"es"`.
#'
#' @return A `ggplot` object.
#'
#' @examples
#' plot_rank("iron", n = 12, type = "food")
#' @export
plot_rank <- function(nutrient = "iron",
                      n = 15,
                      groups = NULL,
                      type = c("food", "all", "preparation"),
                      basis = c("100g", "100kcal", "1000kcal"),
                      decreasing = TRUE,
                      lang = c("en", "es")) {
  type <- match.arg(type)
  basis <- match.arg(basis)
  lang <- match.arg(lang)

  rk <- food_rank(nutrient = nutrient, n = n, groups = groups, type = type,
                  basis = basis, decreasing = decreasing)
  rk$item_lbl <- paste0(
    rk$record_id, " | ",
    ifelse(nchar(rk$food_name_clean) > 38,
           paste0(substr(rk$food_name_clean, 1, 36), "..."),
           rk$food_name_clean)
  )
  rk$item_lbl <- factor(rk$item_lbl, levels = rev(rk$item_lbl))
  nut_lbl <- .nutrient_label(nutrient, lang = lang)

  ggplot2::ggplot(rk, ggplot2::aes(x = .data$item_lbl, y = .data$value,
                                   fill = .data$food_group_code)) +
    ggplot2::geom_col(width = 0.75) +
    ggplot2::coord_flip() +
    ggplot2::scale_fill_manual(values = .tpca_palette(length(unique(rk$food_group_code)))) +
    ggplot2::labs(
      title = sprintf("%s: %s",
                      if (lang == "es") "Ranking nutricional" else "Nutrient Ranking",
                      nut_lbl),
      subtitle = sprintf("Basis: per %s | n = %d", basis, nrow(rk)),
      x = NULL,
      y = sprintf("%s per %s", nut_lbl, basis),
      fill = if (lang == "es") "Grupo" else "Group",
      caption = .tpca_caption(lang)
    ) +
    theme_tpca()
}

#' Plot Nutrient Distribution Across Peruvian Food Groups
#'
#' @description
#' Displays kernel density curves or group-stratified box-and-jitter
#' distributions of a nutritional component across TPCA food groups.
#'
#' @param nutrient Single nutrient variable name (default `"protein"`).
#' @param groups Optional food group codes (`NULL` plots all groups).
#' @param type Record subset: `"food"` (default), `"all"`, or `"preparation"`.
#' @param log_scale Logical; apply `log10(x + 1)` axis scaling for skewed
#'   micronutrients (default `FALSE`).
#' @param lang Label language: `"en"` (default) or `"es"`.
#'
#' @return A `ggplot` object.
#'
#' @examples
#' plot_density("protein", groups = c("A", "E", "F", "T", "U"))
#' @export
plot_density <- function(nutrient = "protein",
                         groups = NULL,
                         type = c("food", "all", "preparation"),
                         log_scale = FALSE,
                         lang = c("en", "es")) {
  type <- match.arg(type)
  lang <- match.arg(lang)
  .validate_nutrients(nutrient, allow_null = FALSE)

  df <- food_data(type = type, groups = groups)
  df <- df[!is.na(df[[nutrient]]), , drop = FALSE]
  nut_lbl <- .nutrient_label(nutrient, lang = lang)

  n_grp <- length(unique(df$food_group_code))
  p <- if (n_grp <= 5L) {
    ggplot2::ggplot(df, ggplot2::aes(x = .data[[nutrient]], fill = .data$food_group_code,
                                     color = .data$food_group_code)) +
      ggplot2::geom_density(alpha = 0.28, linewidth = 0.8) +
      ggplot2::scale_fill_manual(values = .tpca_palette(n_grp)) +
      ggplot2::scale_color_manual(values = .tpca_palette(n_grp)) +
      ggplot2::labs(
        title = sprintf("%s: %s", if (lang == "es") "Distribuci\u00f3n de" else "Distribution of", nut_lbl),
        x = paste0(nut_lbl, " / 100 g"),
        y = if (lang == "es") "Densidad" else "Density",
        fill = if (lang == "es") "Grupo" else "Group",
        color = if (lang == "es") "Grupo" else "Group",
        caption = .tpca_caption(lang)
      )
  } else {
    ggplot2::ggplot(df, ggplot2::aes(x = stats::reorder(.data$food_group_code, .data[[nutrient]], FUN = stats::median),
                                     y = .data[[nutrient]], fill = .data$food_group_code)) +
      ggplot2::geom_boxplot(alpha = 0.8, outlier.alpha = 0.45) +
      ggplot2::coord_flip() +
      ggplot2::scale_fill_manual(values = .tpca_palette(n_grp)) +
      ggplot2::labs(
        title = sprintf("%s: %s", if (lang == "es") "Distribuci\u00f3n por grupo" else "Distribution by Food Group", nut_lbl),
        x = if (lang == "es") "Grupo alimentario" else "Food Group",
        y = paste0(nut_lbl, " / 100 g"),
        caption = .tpca_caption(lang)
      ) +
      ggplot2::theme(legend.position = "none")
  }

  if (isTRUE(log_scale)) {
    if (n_grp <= 5L) {
      p <- p + ggplot2::scale_x_continuous(trans = "log1p")
    } else {
      p <- p + ggplot2::scale_y_continuous(trans = "log1p")
    }
  }
  p + theme_tpca()
}

#' Plot Standardized Nutritional Heatmap Across Selected Foods
#'
#' @description
#' Renders a Viridis colorblind-safe tile heatmap comparing foods across
#' multiple nutrients, using column-wise min--max (`[0, 1]`) or z-score scaling
#' while overlaying exact per-100 g numeric values in each cell.
#'
#' @param foods Character vector of at least 2 TPCA codes, `record_id` keys, or
#'   exact names (or a TPCA tibble).
#' @param nutrients Optional character vector of nutrients.
#' @param scale_nutrients Logical; if `TRUE` (default), scales each nutrient
#'   column to `[0, 1]` for cross-unit color comparability.
#' @param stratum Optional socioeconomic stratum (`"A"`--`"E"`).
#' @param lang Label language: `"en"` (default) or `"es"`.
#'
#' @return A `ggplot` object.
#'
#' @examples
#' plot_heatmap(c("A 1", "A 56", "F 29", "T 2", "U 3"))
#' @export
plot_heatmap <- function(foods,
                         nutrients = c("energy_kcal", "protein", "fat",
                                       "carbohydrate_total", "fiber",
                                       "calcium", "iron", "zinc", "vitamin_c"),
                         scale_nutrients = TRUE,
                         stratum = NULL,
                         lang = c("en", "es")) {
  lang <- match.arg(lang)
  long_df <- food_compare(foods = foods, nutrients = nutrients, basis = "100g",
                          format = "long", stratum = stratum) %>%
    dplyr::group_by(.data$nutrient) %>%
    dplyr::mutate(
      rng = max(.data$value, na.rm = TRUE) - min(.data$value, na.rm = TRUE),
      scaled_val = if (isTRUE(scale_nutrients)) {
        ifelse(is.na(.data$value), NA_real_,
               ifelse(.data$rng == 0, 0.5, (.data$value - min(.data$value, na.rm = TRUE)) / .data$rng))
      } else {
        .data$value
      },
      food_lbl = paste0(.data$record_id, " ", substr(.data$food_name_clean, 1, 24)),
      nut_lbl = paste0(if (lang == "es") .data$spanish_name else .data$english_name, "\n(", .data$unit, ")"),
      txt_lbl = ifelse(is.na(.data$value), "NA", format(round(.data$value, 1), trim = TRUE))
    ) %>%
    dplyr::ungroup()

  ggplot2::ggplot(long_df, ggplot2::aes(x = .data$nut_lbl, y = .data$food_lbl,
                                        fill = .data$scaled_val)) +
    ggplot2::geom_tile(color = "white", linewidth = 0.6) +
    ggplot2::geom_text(ggplot2::aes(label = .data$txt_lbl), size = 3, color = "#111111") +
    ggplot2::scale_fill_gradientn(
      colors = viridisLite::viridis(64L, begin = 0.18, end = 0.98),
      na.value = "#E5E7EB",
      name = if (isTRUE(scale_nutrients)) "Relative [0-1]" else "Value"
    ) +
    ggplot2::labs(
      title = if (lang == "es") "Mapa de calor nutricional (por 100 g)" else "Nutritional Profile Heatmap (per 100 g)",
      x = NULL,
      y = NULL,
      caption = .tpca_caption(lang)
    ) +
    theme_tpca() +
    ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 30, hjust = 1))
}

#' Plot Polar / Radar Multivariate Nutritional Profile
#'
#' @description
#' Renders a normalized polar profile (`[0, 1]` relative to maximum across
#' compared items) comparing up to 6 Peruvian foods simultaneously across
#' multiple nutrients using native `ggplot2::coord_polar()`.
#'
#' @param foods Character vector of 1 to 6 TPCA codes, `record_id` keys, or
#'   exact Spanish names.
#' @param nutrients Character vector of at least 3 nutrients.
#' @param stratum Optional socioeconomic stratum (`"A"`--`"E"`).
#' @param lang Label language: `"en"` (default) or `"es"`.
#'
#' @return A `ggplot` object.
#'
#' @examples
#' plot_radar(c("A 1", "A 56", "A 3"))
#' @export
plot_radar <- function(foods,
                       nutrients = c("protein", "fat", "carbohydrate_total",
                                     "fiber", "calcium", "iron", "zinc", "vitamin_c"),
                       stratum = NULL,
                       lang = c("en", "es")) {
  lang <- match.arg(lang)
  nut_cols <- .validate_nutrients(nutrients, allow_null = FALSE)
  if (length(nut_cols) < 3L) {
    stop("`plot_radar()` requires at least 3 nutrients.", call. = FALSE)
  }

  calc <- food_calculate(foods, basis = "100g", nutrients = nut_cols, stratum = stratum)
  long_df <- tidyr::pivot_longer(calc, cols = dplyr::all_of(nut_cols),
                                 names_to = "nutrient", values_to = "value") %>%
    dplyr::group_by(.data$nutrient) %>%
    dplyr::mutate(
      mx = suppressWarnings(max(.data$value, na.rm = TRUE)),
      rel = ifelse(is.na(.data$value) | !is.finite(.data$mx) | .data$mx <= 0, 0, .data$value / .data$mx)
    ) %>%
    dplyr::ungroup() %>%
    dplyr::mutate(
      food_lbl = paste0(.data$record_id, " - ", substr(.data$food_name_clean, 1, 24)),
      nut_lbl = factor(.nutrient_label(.data$nutrient, lang = lang),
                       levels = unique(.nutrient_label(nut_cols, lang = lang)))
    )

  n_f <- length(unique(long_df$food_lbl))
  ggplot2::ggplot(long_df, ggplot2::aes(x = .data$nut_lbl, y = .data$rel,
                                        group = .data$food_lbl,
                                        color = .data$food_lbl,
                                        fill = .data$food_lbl)) +
    ggplot2::geom_polygon(alpha = 0.16, linewidth = 0.9) +
    ggplot2::geom_point(size = 2.2) +
    ggplot2::coord_polar() +
    ggplot2::scale_y_continuous(limits = c(0, 1.05), breaks = c(0.25, 0.5, 0.75, 1.0)) +
    ggplot2::scale_color_manual(values = .tpca_palette(n_f)) +
    ggplot2::scale_fill_manual(values = .tpca_palette(n_f)) +
    ggplot2::labs(
      title = if (lang == "es") "Perfil nutricional relativo (0-1)" else "Relative Multivariate Nutritional Profile (0-1)",
      x = NULL,
      y = NULL,
      color = if (lang == "es") "Alimento" else "Food",
      fill = if (lang == "es") "Alimento" else "Food",
      caption = .tpca_caption(lang)
    ) +
    theme_tpca()
}

#' Plot Nutrient-by-Nutrient Correlation Matrix
#'
#' @description
#' Visualizes the pairwise Spearman or Pearson correlation matrix from
#' [food_correlation()] using a diverging accessible blue--white--vermilion
#' color scale.
#'
#' @inheritParams food_correlation
#' @param lang Label language: `"en"` (default) or `"es"`.
#'
#' @return A `ggplot` object.
#'
#' @examples
#' plot_correlation(c("protein", "fat", "carbohydrate_total", "fiber", "iron", "zinc", "phosphorus"))
#' @export
plot_correlation <- function(nutrients = c("energy_kcal", "water", "protein", "fat",
                                           "carbohydrate_total", "fiber",
                                           "calcium", "phosphorus", "zinc", "iron"),
                             method = c("spearman", "pearson"),
                             type = c("food", "all", "preparation"),
                             groups = NULL,
                             lang = c("en", "es")) {
  method <- match.arg(method)
  type <- match.arg(type)
  lang <- match.arg(lang)

  cres <- food_correlation(nutrients = nutrients, method = method, type = type, groups = groups)
  rmat <- cres$matrix
  grid_df <- as.data.frame(as.table(rmat), stringsAsFactors = FALSE)
  names(grid_df) <- c("var1", "var2", "r")
  grid_df$txt <- ifelse(is.na(grid_df$r), "", sprintf("%.2f", grid_df$r))

  ggplot2::ggplot(grid_df, ggplot2::aes(x = .data$var1, y = .data$var2, fill = .data$r)) +
    ggplot2::geom_tile(color = "white", linewidth = 0.5) +
    ggplot2::geom_text(ggplot2::aes(label = .data$txt), size = 2.9, color = "#1B263B") +
    ggplot2::scale_fill_gradient2(
      low = "#0072B2", mid = "#F8F9FA", high = "#D55E00",
      midpoint = 0, limits = c(-1, 1),
      name = paste0(tools::toTitleCase(method), " r")
    ) +
    ggplot2::labs(
      title = sprintf("%s (%s)",
                      if (lang == "es") "Matriz de correlaciones nutricionales" else "Nutrient Correlation Matrix",
                      tools::toTitleCase(method)),
      x = NULL,
      y = NULL,
      caption = .tpca_caption(lang)
    ) +
    theme_tpca() +
    ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 35, hjust = 1))
}

#' Plot PCA Biplot of Peruvian Foods and Nutrient Loadings
#'
#' @description
#' Renders a 2D Principal Component biplot (`PC1` vs. `PC2`) from [food_pca()]
#' colored by food group, with scaled nutrient loading arrows overlaid.
#'
#' @param pca_result Optional `"tpca_pca"` object from [food_pca()]. If `NULL`,
#'   runs [food_pca()] with default parameters.
#' @param loadings Logical; overlay nutrient loading vectors if `TRUE` (default).
#' @param lang Label language: `"en"` (default) or `"es"`.
#'
#' @return A `ggplot` object.
#'
#' @examples
#' plot_pca(food_pca(c("protein", "fat", "carbohydrate_total", "fiber", "iron", "zinc", "calcium")))
#' @export
plot_pca <- function(pca_result = NULL,
                     loadings = TRUE,
                     lang = c("en", "es")) {
  lang <- match.arg(lang)
  if (is.null(pca_result)) pca_result <- food_pca()
  if (!inherits(pca_result, "tpca_pca")) {
    stop("`pca_result` must be a 'tpca_pca' object returned by `food_pca()`.", call. = FALSE)
  }

  sc <- pca_result$scores
  ld <- pca_result$loadings
  v1 <- pca_result$variance$pct_variance[1L]
  v2 <- pca_result$variance$pct_variance[2L]
  n_grp <- length(unique(sc$food_group_code))

  p <- ggplot2::ggplot(sc, ggplot2::aes(x = .data$PC1, y = .data$PC2, color = .data$food_group_code)) +
    ggplot2::geom_hline(yintercept = 0, linetype = "dashed", color = "#CBD5E1") +
    ggplot2::geom_vline(xintercept = 0, linetype = "dashed", color = "#CBD5E1") +
    ggplot2::geom_point(alpha = 0.72, size = 2) +
    ggplot2::scale_color_manual(values = .tpca_palette(n_grp)) +
    ggplot2::labs(
      title = if (lang == "es") "An\u00e1lisis de Componentes Principales (PCA)" else "Principal Component Analysis (PCA) Biplot",
      subtitle = sprintf("Complete cases: n = %d | Scale: %s", pca_result$n_complete, pca_result$scale_method),
      x = sprintf("PC1 (%.1f%% variance)", v1),
      y = sprintf("PC2 (%.1f%% variance)", v2),
      color = if (lang == "es") "Grupo" else "Group",
      caption = .tpca_caption(lang)
    ) +
    theme_tpca()

  if (isTRUE(loadings)) {
    mult <- min(
      (max(sc$PC1) - min(sc$PC1)) / pmax(max(ld$PC1) - min(ld$PC1), 1e-6),
      (max(sc$PC2) - min(sc$PC2)) / pmax(max(ld$PC2) - min(ld$PC2), 1e-6)
    ) * 0.42
    ld$xend <- ld$PC1 * mult
    ld$yend <- ld$PC2 * mult
    p <- p +
      ggplot2::geom_segment(
        data = ld,
        ggplot2::aes(x = 0, y = 0, xend = .data$xend, yend = .data$yend),
        inherit.aes = FALSE,
        arrow = ggplot2::arrow(length = ggplot2::unit(0.18, "cm")),
        color = "#1B263B",
        linewidth = 0.65
      ) +
      ggplot2::geom_text(
        data = ld,
        ggplot2::aes(x = .data$xend * 1.1, y = .data$yend * 1.1, label = .data$nutrient),
        inherit.aes = FALSE,
        size = 3.1,
        fontface = "bold",
        color = "#1B263B"
      )
  }
  p
}

#' Plot Food Group Record Counts or Group-Level Nutrient Medians
#'
#' @description
#' Displays either the number of validated unique items across the 15 TPCA
#' groups (`nutrient = NULL`) or group-level median nutrient concentrations when
#' `nutrient` is specified.
#'
#' @param nutrient Optional single nutrient variable name. If `NULL` (default),
#'   plots the number of unique codes per food group.
#' @param include_preparations Logical; include Group S if `TRUE` (default).
#' @param lang Label language: `"en"` (default) or `"es"`.
#'
#' @return A `ggplot` object.
#'
#' @examples
#' plot_groups()
#' plot_groups("iron", include_preparations = FALSE)
#' @export
plot_groups <- function(nutrient = NULL,
                        include_preparations = TRUE,
                        lang = c("en", "es")) {
  lang <- match.arg(lang)
  if (is.null(nutrient)) {
    grp <- food_groups(include_preparations = include_preparations) %>%
      dplyr::mutate(
        lbl = paste0(.data$food_group_code, " - ",
                     if (lang == "es") .data$food_group else .data$food_group_en)
      )
    return(
      ggplot2::ggplot(grp, ggplot2::aes(x = stats::reorder(.data$lbl, .data$n_unique_codes),
                                        y = .data$n_unique_codes, fill = .data$record_type)) +
        ggplot2::geom_col(width = 0.72) +
        ggplot2::geom_text(ggplot2::aes(label = .data$n_unique_codes), hjust = -0.15, size = 3.2) +
        ggplot2::coord_flip(clip = "off") +
        ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0, 0.14))) +
        ggplot2::scale_fill_manual(values = c(food = "#0072B2", preparation = "#D55E00")) +
        ggplot2::labs(
          title = if (lang == "es") "Alimentos y preparaciones por grupo (TPCA 2023)" else "Unique Foods and Preparations by Group (TPCA 2023)",
          x = NULL,
          y = if (lang == "es") "N\u00famero de c\u00f3digos \u00fanicos" else "Number of unique codes",
          fill = if (lang == "es") "Tipo" else "Type",
          caption = .tpca_caption(lang)
        ) +
        theme_tpca()
    )
  }

  tp <- if (isTRUE(include_preparations)) "all" else "food"
  st <- food_stats(nutrients = nutrient, by_group = TRUE, type = tp) %>%
    dplyr::filter(!is.na(.data$median)) %>%
    dplyr::mutate(lbl = paste0(.data$food_group_code, " - ", .data$food_group))
  nut_lbl <- .nutrient_label(nutrient, lang = lang)

  ggplot2::ggplot(st, ggplot2::aes(x = stats::reorder(.data$lbl, .data$median),
                                   y = .data$median, fill = .data$food_group_code)) +
    ggplot2::geom_col(width = 0.72, show.legend = FALSE) +
    ggplot2::coord_flip() +
    ggplot2::scale_fill_manual(values = .tpca_palette(nrow(st))) +
    ggplot2::labs(
      title = sprintf("%s: %s", if (lang == "es") "Mediana por grupo" else "Median by Food Group", nut_lbl),
      x = NULL,
      y = paste0("Median ", nut_lbl, " / 100 g"),
      caption = .tpca_caption(lang)
    ) +
    theme_tpca()
}

#' Plot Stacked Percentage Macronutrient Energy Distribution
#'
#' @description
#' Visualizes the percentage share of macronutrient energy (`Protein`, `Fat`,
#' `Carbohydrate`, `Dietary fiber`) computed by [food_energy_distribution()]
#' across one or more foods.
#'
#' @param foods Character vector of TPCA codes, `record_id` keys, or exact names.
#' @param stratum Optional socioeconomic stratum (`"A"`--`"E"`).
#' @param lang Label language: `"en"` (default) or `"es"`.
#'
#' @return A `ggplot` object.
#'
#' @examples
#' plot_energy(c("A 1", "D 7", "E 32", "T 2", "U 3"))
#' @export
plot_energy <- function(foods, stratum = NULL, lang = c("en", "es")) {
  lang <- match.arg(lang)
  ed <- food_energy_distribution(foods, stratum = stratum)
  long_df <- tidyr::pivot_longer(
    ed,
    cols = c("pct_protein", "pct_fat", "pct_carbohydrate", "pct_fiber"),
    names_to = "macro",
    values_to = "pct"
  ) %>%
    dplyr::mutate(
      macro_lbl = factor(
        .data$macro,
        levels = c("pct_protein", "pct_fat", "pct_carbohydrate", "pct_fiber"),
        labels = if (lang == "es") {
          c("Prote\u00ednas", "Grasas", "Carbohidratos", "Fibra dietaria")
        } else {
          c("Protein", "Fat", "Carbohydrate", "Dietary fiber")
        }
      ),
      food_lbl = paste0(.data$record_id, " - ", substr(.data$food_name_clean, 1, 28))
    ) %>%
    dplyr::filter(!is.na(.data$pct))

  ggplot2::ggplot(long_df, ggplot2::aes(x = .data$food_lbl, y = .data$pct, fill = .data$macro_lbl)) +
    ggplot2::geom_col(width = 0.7) +
    ggplot2::coord_flip() +
    ggplot2::scale_fill_manual(values = c("#0072B2", "#E69F00", "#009E73", "#CC79A7")) +
    ggplot2::labs(
      title = if (lang == "es") "Distribuci\u00f3n porcentual de energ\u00eda (%)" else "Percentage Macronutrient Energy Distribution (%)",
      x = NULL,
      y = "% of Atwater macronutrient energy",
      fill = if (lang == "es") "Componente" else "Macronutrient",
      caption = .tpca_caption(lang)
    ) +
    theme_tpca()
}

#' Plot Top Dietary Food Sources of a Nutrient
#'
#' @description
#' Visualizes the output of [intake_sources()] (or computes it directly from a
#' `"tpca_intake"` object) as a ranked horizontal contribution bar chart.
#'
#' @param x Output tibble from [intake_sources()] OR a `"tpca_intake"` object
#'   from [intake_calculate()].
#' @param nutrient Nutrient name when `x` is a `"tpca_intake"` object (default `"iron"`).
#' @param top_n Maximum number of sources displayed (default `12`).
#' @param lang Label language: `"en"` (default) or `"es"`.
#'
#' @return A `ggplot` object.
#'
#' @examples
#' recall_df <- data.frame(
#'   participant_id = c("ID01", "ID01", "ID02", "ID02"),
#'   day = c(1, 1, 1, 1),
#'   food_code = c("A 1", "F 29", "A 56", "T 2"),
#'   grams = c(60, 80, 70, 120)
#' )
#' plot_sources(intake_calculate(recall_df), nutrient = "iron")
#' @export
plot_sources <- function(x, nutrient = "iron", top_n = 12, lang = c("en", "es")) {
  lang <- match.arg(lang)
  src <- if (inherits(x, "tpca_intake")) {
    intake_sources(x, nutrient = nutrient, top_n = top_n)
  } else if (is.data.frame(x) && all(c("pct_contribution", "nutrient") %in% names(x))) {
    head(x, as.integer(top_n))
  } else {
    stop("`x` must be produced by `intake_sources()` or `intake_calculate()`.", call. = FALSE)
  }

  src$lbl <- if ("food_name_clean" %in% names(src)) {
    paste0(src$record_id, " - ", substr(src$food_name_clean, 1, 32))
  } else {
    paste0(src$food_group_code, " - ", src$food_group)
  }
  src$lbl <- factor(src$lbl, levels = rev(src$lbl))
  nut_lbl <- .nutrient_label(src$nutrient[1L], lang = lang)

  ggplot2::ggplot(src, ggplot2::aes(x = .data$lbl, y = .data$pct_contribution,
                                    fill = .data$food_group_code)) +
    ggplot2::geom_col(width = 0.72) +
    ggplot2::geom_text(ggplot2::aes(label = sprintf("%.1f%%", .data$pct_contribution)),
                       hjust = -0.1, size = 3.1) +
    ggplot2::coord_flip(clip = "off") +
    ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = c(0, 0.16))) +
    ggplot2::scale_fill_manual(values = .tpca_palette(length(unique(src$food_group_code)))) +
    ggplot2::labs(
      title = sprintf("%s: %s",
                      if (lang == "es") "Principales fuentes alimentarias" else "Top Dietary Food Sources",
                      nut_lbl),
      x = NULL,
      y = if (lang == "es") "% del aporte total observado" else "% of total observed intake",
      fill = if (lang == "es") "Grupo" else "Group",
      caption = .tpca_caption(lang)
    ) +
    theme_tpca()
}

#' Plot Missing Data and Analytical Completeness Across Nutrients
#'
#' @description
#' Visualizes the proportion of missing (`NA`, printed as bullet in TPCA 2023)
#' values across all 22 nutritional components, either overall (horizontal bar
#' chart) or stratified by food group (completeness heatmap).
#'
#' @param by_group Logical; if `FALSE` (default), plots overall `%` missing by
#'   nutrient; if `TRUE`, plots a food-group by nutrient completeness heatmap.
#' @param type Record subset: `"all"` (default), `"food"`, or `"preparation"`.
#' @param lang Label language: `"en"` (default) or `"es"`.
#'
#' @return A `ggplot` object.
#'
#' @examples
#' plot_missing(type = "food")
#' plot_missing(by_group = TRUE, type = "all")
#' @export
plot_missing <- function(by_group = FALSE,
                         type = c("all", "food", "preparation"),
                         lang = c("en", "es")) {
  type <- match.arg(type)
  lang <- match.arg(lang)
  ms <- data_missing(by_group = by_group, type = type)

  if (!isTRUE(by_group)) {
    ms$lbl <- .nutrient_label(ms$nutrient, lang = lang)
    return(
      ggplot2::ggplot(ms, ggplot2::aes(x = stats::reorder(.data$lbl, .data$pct_missing),
                                       y = .data$pct_missing, fill = .data$pct_completeness)) +
        ggplot2::geom_col(width = 0.72) +
        ggplot2::coord_flip() +
        ggplot2::scale_fill_gradientn(colors = viridisLite::viridis(32L, begin = 0.2, end = 0.92),
                                      limits = c(0, 100), name = "% Complete") +
        ggplot2::labs(
          title = if (lang == "es") "Datos faltantes por nutriente (%)" else "Missing Data Profile by Nutrient (%)",
          subtitle = sprintf("Record scope: %s", type),
          x = NULL,
          y = if (lang == "es") "% de registros sin dato (NA)" else "% Missing (unreported in TPCA 2023)",
          caption = .tpca_caption(lang)
        ) +
        theme_tpca()
    )
  }

  ggplot2::ggplot(ms, ggplot2::aes(x = .data$nutrient, y = .data$food_group_code,
                                   fill = .data$pct_completeness)) +
    ggplot2::geom_tile(color = "white", linewidth = 0.4) +
    ggplot2::scale_fill_gradientn(colors = viridisLite::viridis(32L, begin = 0.15, end = 0.95),
                                  limits = c(0, 100), name = "% Complete") +
    ggplot2::labs(
      title = if (lang == "es") "Cobertura nutricional por grupo (%)" else "Nutritional Coverage Heatmap by Food Group (%)",
      x = NULL,
      y = if (lang == "es") "Grupo alimentario" else "Food Group",
      caption = .tpca_caption(lang)
    ) +
    theme_tpca() +
    ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 40, hjust = 1))
}
