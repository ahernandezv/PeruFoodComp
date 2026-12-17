# Internal check for mathematically redundant / deterministic variables in multivariate analysis
.check_redundant_nutrients <- function(nutrients, exclude_redundant = TRUE) {
  out <- nutrients
  dropped <- character(0)

  # 1. energy_kj = 4.184 * energy_kcal (exact linear multiple)
  if (all(c("energy_kcal", "energy_kj") %in% out)) {
    if (isTRUE(exclude_redundant)) {
      out <- setdiff(out, "energy_kj")
      dropped <- c(dropped, "energy_kj (collinear multiple of energy_kcal: 1 kcal = 4.184 kJ)")
    } else {
      warning("Both `energy_kcal` and `energy_kj` included simultaneously; they are linearly collinear (1 kcal = 4.184 kJ).",
              call. = FALSE)
    }
  }

  # 2. carbohydrate_total = carbohydrate_available + fiber
  if (all(c("carbohydrate_total", "carbohydrate_available", "fiber") %in% out)) {
    if (isTRUE(exclude_redundant)) {
      out <- setdiff(out, "carbohydrate_total")
      dropped <- c(dropped, "carbohydrate_total (linear sum of carbohydrate_available + fiber)")
    } else {
      warning("`carbohydrate_total`, `carbohydrate_available`, and `fiber` included simultaneously (exact linear dependency).",
              call. = FALSE)
    }
  }

  # 3. Proximate compositional closure: water + protein + fat + carbohydrate_total + ash = 100
  prox5 <- c("water", "protein", "fat", "carbohydrate_total", "ash")
  prox5_av <- c("water", "protein", "fat", "carbohydrate_available", "fiber", "ash")
  if (all(prox5 %in% out) || all(prox5_av %in% out)) {
    if (isTRUE(exclude_redundant)) {
      out <- setdiff(out, "ash")
      dropped <- c(dropped, "ash (removed to break 100 g proximate compositional closure)")
    } else {
      warning("All proximate components summing to 100 g are included simultaneously (compositional closure singularity).",
              call. = FALSE)
    }
  }

  if (length(dropped) > 0L) {
    message("Excluded redundant variable(s) for methodological validity: ", paste(dropped, collapse = "; "))
  }
  out
}

#' Descriptive Statistics of Nutritional Composition by Food Group
#'
#' @description
#' Computes comprehensive parametric and non-parametric descriptive statistics
#' (`n_total`, `n_valid`, `n_missing`, `pct_missing`, `n_zero`, `mean`, `sd`,
#' `cv_pct`, `min`, `p25`, `median`, `p75`, `iqr`, `max`, `skewness`) across
#' Peruvian food groups or the complete table.
#'
#' @param nutrients Optional character vector of nutrients (all 22 by default).
#' @param by_group Logical; if `TRUE` (default), stratifies statistics by
#'   `food_group_code` and `food_group`.
#' @param type Record subset: `"food"` (default, Groups A--U), `"all"`, or
#'   `"preparation"`.
#' @param groups Optional character vector of food group codes.
#'
#' @return A tibble of descriptive statistics with units.
#'
#' @examples
#' food_stats(nutrients = c("protein", "iron"), groups = c("A", "T", "F"))
#' food_stats(nutrients = "energy_kcal", by_group = FALSE)
#' @export
food_stats <- function(nutrients = NULL,
                       by_group = TRUE,
                       type = c("food", "all", "preparation"),
                       groups = NULL) {
  type <- match.arg(type)
  nut_cols <- .validate_nutrients(nutrients, allow_null = TRUE)
  df <- food_data(type = type, groups = groups)
  comp <- PeruFoodComp::tpca_components

  calc_one <- function(v) {
    n_tot <- length(v)
    ok <- v[!is.na(v)]
    n_ok <- length(ok)
    if (n_ok == 0L) {
      return(tibble::tibble(
        n_total = n_tot, n_valid = 0L, n_missing = n_tot, pct_missing = 100,
        n_zero = NA_integer_, mean = NA_real_, sd = NA_real_, cv_pct = NA_real_,
        min = NA_real_, p25 = NA_real_, median = NA_real_, p75 = NA_real_,
        iqr = NA_real_, max = NA_real_, skewness = NA_real_
      ))
    }
    m <- mean(ok)
    s <- if (n_ok > 1L) stats::sd(ok) else NA_real_
    sk <- if (n_ok > 2L && !is.na(s) && s > 0) mean(((ok - m) / s)^3) else NA_real_
    qs <- as.numeric(stats::quantile(ok, c(0.25, 0.50, 0.75)))
    tibble::tibble(
      n_total = n_tot,
      n_valid = n_ok,
      n_missing = n_tot - n_ok,
      pct_missing = round(100 * (n_tot - n_ok) / n_tot, 1),
      n_zero = sum(ok == 0),
      mean = round(m, 3),
      sd = round(s, 3),
      cv_pct = if (!is.na(s) && m > 0) round(100 * s / m, 1) else NA_real_,
      min = min(ok),
      p25 = round(qs[1L], 3),
      median = round(qs[2L], 3),
      p75 = round(qs[3L], 3),
      iqr = round(qs[3L] - qs[1L], 3),
      max = max(ok),
      skewness = round(sk, 3)
    )
  }

  splits <- if (isTRUE(by_group)) split(df, df$food_group_code) else list(ALL = df)
  res <- list()
  for (g_nm in names(splits)) {
    sub <- splits[[g_nm]]
    for (nc in nut_cols) {
      st <- calc_one(sub[[nc]])
      u <- comp$unit_display[comp$variable_name == nc][1L]
      prefix <- if (isTRUE(by_group)) {
        tibble::tibble(food_group_code = sub$food_group_code[1L],
                       food_group = sub$food_group[1L],
                       nutrient = nc, unit = u)
      } else {
        tibble::tibble(nutrient = nc, unit = u)
      }
      res[[length(res) + 1L]] <- dplyr::bind_cols(prefix, st)
    }
  }
  dplyr::bind_rows(res)
}

#' Empirical Percentiles of Nutritional Composition
#'
#' @description
#' Computes arbitrary empirical quantiles for selected nutritional components
#' across Peruvian foods or food groups.
#'
#' @param nutrients Optional character vector of nutrients (all 22 by default).
#' @param probs Numeric vector of probabilities in `[0, 1]` (default
#'   `c(0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95)`).
#' @param by_group Logical; stratify by food group if `TRUE` (default `FALSE`).
#' @param type Record subset: `"food"` (default), `"all"`, or `"preparation"`.
#' @param groups Optional food group codes.
#'
#' @return A wide tibble of empirical percentiles per nutrient (and group).
#'
#' @examples
#' food_percentiles(c("energy_kcal", "protein", "iron", "calcium"))
#' @export
food_percentiles <- function(nutrients = NULL,
                             probs = c(0.05, 0.10, 0.25, 0.50, 0.75, 0.90, 0.95),
                             by_group = FALSE,
                             type = c("food", "all", "preparation"),
                             groups = NULL) {
  type <- match.arg(type)
  if (!is.numeric(probs) || length(probs) == 0L || any(is.na(probs)) || any(probs < 0 | probs > 1)) {
    stop("`probs` must be a numeric vector of probabilities in [0, 1].", call. = FALSE)
  }
  nut_cols <- .validate_nutrients(nutrients, allow_null = TRUE)
  df <- food_data(type = type, groups = groups)
  comp <- PeruFoodComp::tpca_components
  p_names <- paste0("p", formatC(round(probs * 100, 1), format = "fg"))

  splits <- if (isTRUE(by_group)) split(df, df$food_group_code) else list(ALL = df)
  rows <- list()
  for (g_nm in names(splits)) {
    sub <- splits[[g_nm]]
    for (nc in nut_cols) {
      ok <- sub[[nc]][!is.na(sub[[nc]])]
      u <- comp$unit_display[comp$variable_name == nc][1L]
      qvals <- if (length(ok) == 0L) rep(NA_real_, length(probs)) else round(as.numeric(stats::quantile(ok, probs = probs)), 3)
      names(qvals) <- p_names
      base_r <- if (isTRUE(by_group)) {
        tibble::tibble(food_group_code = sub$food_group_code[1L], food_group = sub$food_group[1L],
                       nutrient = nc, unit = u, n_valid = length(ok))
      } else {
        tibble::tibble(nutrient = nc, unit = u, n_valid = length(ok))
      }
      rows[[length(rows) + 1L]] <- dplyr::bind_cols(base_r, tibble::as_tibble_row(qvals))
    }
  }
  dplyr::bind_rows(rows)
}

#' Correlation Analysis Across Nutritional Components
#'
#' @description
#' Computes pairwise-complete rank (`"spearman"`, default for right-skewed
#' micronutrient distributions) or linear (`"pearson"`) correlations among
#' nutritional components, automatically screening out deterministic/collinear
#' duplicates (such as `energy_kj` alongside `energy_kcal`) when
#' `exclude_redundant = TRUE`.
#'
#' @param nutrients Optional character vector of at least 2 nutrients.
#' @param method Correlation estimator: `"spearman"` (default) or `"pearson"`.
#' @param type Record subset: `"food"` (default), `"all"`, or `"preparation"`.
#' @param groups Optional food group codes.
#' @param exclude_redundant Logical; if `TRUE` (default), removes deterministically
#'   redundant variables (`energy_kj` when `energy_kcal` is present;
#'   `carbohydrate_total` when both `carbohydrate_available` and `fiber` are
#'   present).
#'
#' @return A list with `$matrix` (correlation matrix), `$n_matrix` (pairwise
#'   complete sample sizes), and `$pairs` (tidy tibble with `nutrient_1`,
#'   `nutrient_2`, `r`, `n_complete`, `p_value`).
#'
#' @examples
#' cor_res <- food_correlation(c("protein", "fat", "iron", "zinc", "phosphorus"))
#' head(cor_res$pairs)
#' @export
food_correlation <- function(nutrients = NULL,
                             method = c("spearman", "pearson"),
                             type = c("food", "all", "preparation"),
                             groups = NULL,
                             exclude_redundant = TRUE) {
  method <- match.arg(method)
  type <- match.arg(type)
  nut_cols <- if (is.null(nutrients)) {
    c("energy_kcal", "water", "protein", "fat", "carbohydrate_total", "fiber",
      "calcium", "phosphorus", "zinc", "iron", "sodium", "potassium",
      "vitamin_a", "thiamin", "riboflavin", "niacin", "vitamin_c")
  } else {
    .validate_nutrients(nutrients, allow_null = FALSE)
  }
  nut_cols <- .check_redundant_nutrients(nut_cols, exclude_redundant = exclude_redundant)
  if (length(nut_cols) < 2L) {
    stop("At least 2 non-redundant nutrients are required for correlation analysis.", call. = FALSE)
  }

  df <- food_data(type = type, groups = groups)
  mat <- as.matrix(df[, nut_cols, drop = FALSE])
  rmat <- suppressWarnings(stats::cor(mat, use = "pairwise.complete.obs", method = method))

  k <- length(nut_cols)
  nmat <- matrix(0L, nrow = k, ncol = k, dimnames = list(nut_cols, nut_cols))
  pairs_list <- list()

  for (i in seq_len(k)) {
    nmat[i, i] <- sum(!is.na(mat[, i]))
    if (i < k) {
      for (j in (i + 1L):k) {
        ok <- !is.na(mat[, i]) & !is.na(mat[, j])
        nij <- sum(ok)
        nmat[i, j] <- nij
        nmat[j, i] <- nij
        pval <- if (nij >= 4L && stats::sd(mat[ok, i]) > 0 && stats::sd(mat[ok, j]) > 0) {
          suppressWarnings(stats::cor.test(mat[ok, i], mat[ok, j], method = method)$p.value)
        } else {
          NA_real_
        }
        pairs_list[[length(pairs_list) + 1L]] <- tibble::tibble(
          nutrient_1 = nut_cols[i],
          nutrient_2 = nut_cols[j],
          method = method,
          r = round(rmat[i, j], 4),
          n_complete = nij,
          p_value = signif(pval, 4)
        )
      }
    }
  }

  pairs_df <- dplyr::bind_rows(pairs_list) %>%
    dplyr::arrange(dplyr::desc(abs(.data$r)))

  list(matrix = round(rmat, 4), n_matrix = nmat, pairs = pairs_df, method = method)
}

#' Principal Component Analysis (PCA) of Peruvian Food Composition Profiles
#'
#' @description
#' Performs standardized Principal Component Analysis (`stats::prcomp()`) on
#' complete cases across selected nutrients, enforcing methodological checks
#' against collinear/redundant nutrient definitions (e.g., `energy_kcal` +
#' `energy_kj`, carbohydrate sum identities, and 100 g proximate closure) and
#' offering optional `log1p` transformation before z-score scaling to stabilize
#' right-skewed micronutrients.
#'
#' @param nutrients Character vector of nutrients (defaults to a balanced
#'   10-component macro/micronutrient panel).
#' @param type Record subset: `"food"` (default), `"all"`, or `"preparation"`.
#' @param groups Optional food group codes.
#' @param scale_method Scaling transformation: `"zscore"` (default, centered and
#'   SD-scaled) or `"log1p_zscore"` (`log(1 + x)` followed by z-score scaling).
#' @param exclude_redundant Logical; if `TRUE` (default), automatically drops
#'   deterministically collinear variables before SVD.
#'
#' @return An S3 list of class `"tpca_pca"` containing:
#'   - `variance`: Tibble of eigenvalues, `%` variance explained, and cumulative `%`.
#'   - `loadings`: Tibble of variable loadings across principal components.
#'   - `scores`: Tibble of food metadata joined with `PC1`..`PCk` scores.
#'   - `n_complete`, `n_excluded_missing`, `nutrients_used`, `scale_method`, and `prcomp_obj`.
#'
#' @examples
#' pca_out <- food_pca(c("protein", "fat", "carbohydrate_total", "fiber",
#'                       "calcium", "iron", "zinc", "phosphorus"))
#' pca_out$variance
#' @export
food_pca <- function(nutrients = c("protein", "fat", "carbohydrate_total", "fiber",
                                   "calcium", "phosphorus", "zinc", "iron",
                                   "thiamin", "riboflavin", "niacin", "vitamin_c"),
                     type = c("food", "all", "preparation"),
                     groups = NULL,
                     scale_method = c("zscore", "log1p_zscore"),
                     exclude_redundant = TRUE) {
  type <- match.arg(type)
  scale_method <- match.arg(scale_method)
  nut_cols <- .validate_nutrients(nutrients, allow_null = FALSE)
  nut_cols <- .check_redundant_nutrients(nut_cols, exclude_redundant = exclude_redundant)
  if (length(nut_cols) < 3L) {
    stop("PCA requires at least 3 non-redundant nutrients.", call. = FALSE)
  }

  df <- food_data(type = type, groups = groups)
  cc <- stats::complete.cases(df[, nut_cols, drop = FALSE])
  df_cc <- df[cc, , drop = FALSE]
  if (nrow(df_cc) < length(nut_cols) + 2L) {
    stop(
      sprintf("Insufficient complete records (%d) for PCA across %d nutrients; reduce high-missingness variables.",
              nrow(df_cc), length(nut_cols)),
      call. = FALSE
    )
  }

  mat <- as.matrix(df_cc[, nut_cols, drop = FALSE])
  storage.mode(mat) <- "double"
  if (scale_method == "log1p_zscore") {
    mat <- log1p(pmax(mat, 0))
  }

  # Drop zero-variance columns if any inside a restricted group subset
  sds <- apply(mat, 2L, stats::sd)
  if (any(sds == 0)) {
    zero_v <- nut_cols[sds == 0]
    warning(sprintf("Dropped zero-variance nutrient(s) in subset: %s", paste(zero_v, collapse = ", ")),
            call. = FALSE)
    mat <- mat[, sds > 0, drop = FALSE]
    nut_cols <- nut_cols[sds > 0]
  }

  fit <- stats::prcomp(mat, center = TRUE, scale. = TRUE)
  eig <- fit$sdev^2
  pct_v <- 100 * eig / sum(eig)

  var_tbl <- tibble::tibble(
    component = paste0("PC", seq_along(eig)),
    sd = round(fit$sdev, 4),
    eigenvalue = round(eig, 4),
    pct_variance = round(pct_v, 2),
    cumulative_pct = round(cumsum(pct_v), 2)
  )

  load_df <- tibble::as_tibble(round(fit$rotation, 4), rownames = "nutrient")
  score_df <- dplyr::bind_cols(
    df_cc[, c("record_id", "food_code", "food_name_clean", "food_group_code", "food_group"), drop = FALSE],
    tibble::as_tibble(round(fit$x, 4))
  )

  out <- list(
    variance = var_tbl,
    loadings = load_df,
    scores = score_df,
    nutrients_used = nut_cols,
    scale_method = scale_method,
    n_total = nrow(df),
    n_complete = nrow(df_cc),
    n_excluded_missing = nrow(df) - nrow(df_cc),
    prcomp_obj = fit
  )
  class(out) <- c("tpca_pca", "list")
  out
}

#' Multivariate Clustering of Peruvian Foods by Nutritional Profile
#'
#' @description
#' Partitions complete-case foods into `k` clusters using standardized `k`-means
#' or Ward's hierarchical clustering (`"ward.D2"`), enforcing non-redundancy
#' screening across input variables.
#'
#' @param nutrients Character vector of at least 2 nutrients.
#' @param k Integer number of clusters (`>= 2`, default `5`).
#' @param method Clustering algorithm: `"kmeans"` (default) or `"ward.D2"`
#'   (agglomerative hierarchical clustering).
#' @param scale_method Feature scaling: `"zscore"` (default) or `"log1p_zscore"`.
#' @param type Record subset: `"food"` (default), `"all"`, or `"preparation"`.
#' @param groups Optional food group codes.
#' @param exclude_redundant Logical; drop deterministically collinear variables
#'   (default `TRUE`).
#' @param seed Integer random seed for reproducible `k`-means initialization
#'   (default `2023`).
#'
#' @return A list of class `"tpca_cluster"` containing `$assignments` (foods
#'   with `cluster` label), `$centroids` (original-scale cluster nutrient means
#'   and cluster sizes), and clustering metadata.
#'
#' @examples
#' cl <- food_cluster(c("protein", "fat", "carbohydrate_total", "fiber", "iron"), k = 4)
#' cl$centroids
#' @export
food_cluster <- function(nutrients = c("protein", "fat", "carbohydrate_total",
                                       "fiber", "calcium", "iron", "zinc"),
                         k = 5,
                         method = c("kmeans", "ward.D2"),
                         scale_method = c("zscore", "log1p_zscore"),
                         type = c("food", "all", "preparation"),
                         groups = NULL,
                         exclude_redundant = TRUE,
                         seed = 2023) {
  method <- match.arg(method)
  scale_method <- match.arg(scale_method)
  type <- match.arg(type)
  if (!is.numeric(k) || length(k) != 1L || k < 2) {
    stop("`k` must be an integer >= 2.", call. = FALSE)
  }
  k <- as.integer(k)

  nut_cols <- .validate_nutrients(nutrients, allow_null = FALSE)
  nut_cols <- .check_redundant_nutrients(nut_cols, exclude_redundant = exclude_redundant)
  if (length(nut_cols) < 2L) {
    stop("Clustering requires at least 2 non-redundant nutrients.", call. = FALSE)
  }

  df <- food_data(type = type, groups = groups)
  df_cc <- df[stats::complete.cases(df[, nut_cols, drop = FALSE]), , drop = FALSE]
  if (nrow(df_cc) <= k) {
    stop(sprintf("Number of complete cases (%d) must exceed `k` (%d).", nrow(df_cc), k), call. = FALSE)
  }

  mat <- as.matrix(df_cc[, nut_cols, drop = FALSE])
  storage.mode(mat) <- "double"
  smat <- if (scale_method == "log1p_zscore") scale(log1p(pmax(mat, 0))) else scale(mat)

  cl_vec <- if (method == "kmeans") {
    if (!is.null(seed)) {
      had_seed <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
      old_seed <- if (had_seed) get(".Random.seed", envir = globalenv(), inherits = FALSE) else NULL
      on.exit({
        if (had_seed) {
          assign(".Random.seed", old_seed, envir = globalenv())
        } else if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) {
          rm(".Random.seed", envir = globalenv())
        }
      }, add = TRUE)
      set.seed(as.integer(seed))
    }
    stats::kmeans(smat, centers = k, nstart = 25L)$cluster
  } else {
    hc <- stats::hclust(stats::dist(smat, method = "euclidean"), method = "ward.D2")
    stats::cutree(hc, k = k)
  }

  assign_df <- df_cc[, c("record_id", "food_code", "food_name_clean", "food_group_code",
                         "food_group", nut_cols), drop = FALSE]
  assign_df$cluster <- factor(paste0("Cluster_", cl_vec), levels = paste0("Cluster_", seq_len(k)))

  centroids <- assign_df %>%
    dplyr::group_by(.data$cluster) %>%
    dplyr::summarise(
      n_foods = dplyr::n(),
      dplyr::across(dplyr::all_of(nut_cols), ~ round(mean(.x, na.rm = TRUE), 2)),
      .groups = "drop"
    )

  out <- list(
    assignments = assign_df,
    centroids = centroids,
    method = method,
    k = k,
    nutrients_used = nut_cols,
    n_complete = nrow(df_cc)
  )
  class(out) <- c("tpca_cluster", "list")
  out
}
