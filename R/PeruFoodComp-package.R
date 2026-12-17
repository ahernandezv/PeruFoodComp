#' @keywords internal
#' @section Original Data Attribution:
#' `PeruFoodComp` is an independent scientific software implementation of the
#' *Tablas Peruanas de Composicion de Alimentos 2023* (11th digital edition,
#' March 2025; ISBN 978-612-310-178-7), authored by Maria Mercedes Reyes Garcia,
#' Victor Ivan Gomez Sanchez Prieto, and Cecilia Mirtha Espinoza Barrientos at
#' the Centro Nacional de Alimentacion, Nutricion y Vida Saludable (CENAN),
#' Instituto Nacional de Salud (INS), Ministerio de Salud del Peru (MINSA).
#'
#' Authorship of the primary nutritional values belongs exclusively to the
#' original authors and institutions. `PeruFoodComp` does not constitute a new
#' official table and does not imply institutional endorsement by INS or MINSA.
#' Please cite both the original TPCA 2023 publication and the `PeruFoodComp`
#' R package (see `citation("PeruFoodComp")` and [food_citation()]).
#'
#' @importFrom bslib bs_theme
#' @importFrom dplyr %>%
#' @importFrom DT datatable
#' @importFrom plotly ggplotly
#' @importFrom readxl read_excel
#' @importFrom rlang .data
#' @importFrom stats complete.cases cor cor.test dist hclust IQR kmeans median prcomp quantile sd setNames
#' @importFrom utils head tail write.csv
"_PACKAGE"

utils::globalVariables(c(
  "tpca2023",
  "tpca_foods",
  "tpca_preparations",
  "tpca_groups",
  "tpca_components",
  "tpca_metadata",
  "tpca_atwater",
  "tpca_conversion"
))
