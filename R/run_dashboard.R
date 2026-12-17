.perufoodcomp_env <- new.env(parent = emptyenv())
.perufoodcomp_env$dashboard_lang <- "es"

.get_dashboard_lang <- function() {
  .perufoodcomp_env$dashboard_lang
}

#' Launch the Interactive PeruFoodComp Explorer Shiny Dashboard
#'
#' @description
#' Launches **PeruFoodComp Explorer**, a modern, responsive, bilingual
#' (`ES`/`EN`) Shiny application built on `bslib` that exposes all 11 modules of
#' `PeruFoodComp`:
#' 1. Overview
#' 2. Food Explorer
#' 3. Nutrient Calculator
#' 4. Food Comparison
#' 5. Nutrient Ranking
#' 6. Recipe Builder
#' 7. Dietary Assessment (`R24h` / Food Records / Survey upload & linkage)
#' 8. Food Analytics (Descriptive stats, Correlations, PCA, Clustering)
#' 9. Data Quality & PDF Audit Results
#' 10. Data Download (CSV, Excel, RDS, Dictionary, Citation, Metadata)
#' 11. About and Credits (INS/MINSA/CENAN attribution & independence notice)
#'
#' All dietary files uploaded in Module 7 are processed strictly locally in the
#' user's R session with zero telemetry or external data transmission.
#'
#' @param lang Initial interface language: `"es"` (Spanish, default) or `"en"`
#'   (English). Can also be toggled live inside the dashboard navbar.
#' @param launch.browser Logical; open in default web browser (defaults to
#'   `interactive()`).
#' @param port Optional integer TCP port for `shiny::runApp()`.
#' @param host IPv4 bind address (default `"127.0.0.1"`).
#' @param return_app Logical; if `TRUE`, returns the `shiny.appobj` without
#'   blocking (useful for automated testing and embedding). Default `FALSE`.
#'
#' @return Invisibly runs the Shiny app (or returns a `shiny.appobj` when
#'   `return_app = TRUE`).
#'
#' @examples
#' if (interactive()) {
#'   run_dashboard()
#' }
#' @export
run_dashboard <- function(lang = c("es", "en"),
                          launch.browser = interactive(),
                          port = NULL,
                          host = "127.0.0.1",
                          return_app = FALSE) {
  lang <- match.arg(lang)
  app_dir <- system.file("shiny", package = "PeruFoodComp")
  if (!nzchar(app_dir) || !dir.exists(app_dir)) {
    # Fallback during devtools::load_all() before installation
    if (dir.exists("inst/shiny")) {
      app_dir <- normalizePath("inst/shiny", winslash = "/", mustWork = TRUE)
    } else {
      stop("Could not locate the PeruFoodComp Explorer directory in `inst/shiny`.", call. = FALSE)
    }
  }

  old_lang <- .perufoodcomp_env$dashboard_lang
  .perufoodcomp_env$dashboard_lang <- lang
  app_obj <- suppressWarnings(shiny::shinyAppDir(appDir = app_dir))

  if (isTRUE(return_app)) {
    return(app_obj)
  }

  on.exit({
    .perufoodcomp_env$dashboard_lang <- old_lang
  }, add = TRUE)

  shiny::runApp(
    appDir = app_obj,
    launch.browser = launch.browser,
    port = port,
    host = host
  )
}
