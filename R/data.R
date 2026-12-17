#' Peruvian Food Composition Tables 2023 (Complete Validated Database)
#'
#' @description
#' Complete, cell-by-cell audited nutritional composition dataset from the
#' *Tablas Peruanas de Composicion de Alimentos 2023* (11th digital edition,
#' March 2025; ISBN 978-612-310-178-7), published by the Instituto Nacional de
#' Salud (INS), Ministerio de Salud del Peru (MINSA), and Centro Nacional de
#' Alimentacion, Nutricion y Vida Saludable (CENAN).
#'
#' Contains 2,228 validated records across 1,692 unique official alphanumeric
#' codes: 1,125 individual foods across 14 food groups (Groups A--U, expressed
#' per 100 g of edible portion) and 1,103 preparation records corresponding to
#' 567 unique prepared dishes in Group S (expressed per 100 g of preparation,
#' stratified across ENCONUT socioeconomic strata A--E or laboratory chemical
#' analysis).
#'
#' @format A tibble with 2,228 rows and 36 variables:
#' \describe{
#'   \item{record_id}{Unique primary key per row (e.g., `"A1"`, `"SE1_A"`).}
#'   \item{food_code}{Official alphanumeric TPCA code as printed (e.g., `"A 1"`, `"SE 1"`).}
#'   \item{food_code_norm}{Compact TPCA code without internal spaces (e.g., `"A1"`, `"SE1"`).}
#'   \item{food_name}{Official Spanish denomination verbatim from TPCA 2023 (including footnote asterisks).}
#'   \item{food_name_clean}{Official Spanish name without trailing footnote asterisks.}
#'   \item{food_group_code}{Official food group letter (`"A"`--`"U"` for foods; `"S"` for preparations).}
#'   \item{food_group}{Official Spanish food group denomination.}
#'   \item{record_type}{Record category: `"food"` (n = 1,125) or `"preparation"` (n = 1,103).}
#'   \item{subgroup_code}{Group S subgroup prefix (`"SE"`, `"SS"`, `"SR"`, `"SB"`, `"SP"`; `NA` for Groups A--U).}
#'   \item{subgroup}{Group S subgroup name in Spanish (`NA` for Groups A--U).}
#'   \item{stratum}{Socioeconomic stratum (`"A"`--`"E"`) from the INEI-CENAN ENCONUT survey (`NA` for Groups A--U and lab-analyzed Group S preparations).}
#'   \item{energy_kcal}{Energy in kilocalories per 100 g (`<ENERC>`, kcal, 0 decimals).}
#'   \item{energy_kj}{Energy in kilojoules per 100 g (`<ENERC>`, kJ, 0 decimals; 1 kcal = 4.184 kJ).}
#'   \item{water}{Water / moisture content (`<WATER>`, g/100 g, 1 decimal).}
#'   \item{protein}{Total protein (`<PROCNT>`, g/100 g, 1 decimal).}
#'   \item{fat}{Total fat / lipids (`<FAT>`, g/100 g, 1 decimal).}
#'   \item{carbohydrate_total}{Total carbohydrates by difference including fiber (`<CHOCDF>`, g/100 g, 1 decimal).}
#'   \item{carbohydrate_available}{Available carbohydrates excluding dietary fiber (`<CHOAVL>`, g/100 g, 1 decimal).}
#'   \item{fiber}{Total dietary fiber by AOAC enzymatic-gravimetric method (`<FIBTG>`, g/100 g, 1 decimal).}
#'   \item{ash}{Ash (`<ASH>`, g/100 g, 1 decimal).}
#'   \item{calcium}{Calcium (`<CA>`, mg/100 g, 0 decimals).}
#'   \item{phosphorus}{Phosphorus (`<P>`, mg/100 g, 0 decimals).}
#'   \item{zinc}{Zinc (`<ZN>`, mg/100 g, 2 decimals).}
#'   \item{iron}{Iron (`<FE>`, mg/100 g, 2 decimals).}
#'   \item{sodium}{Sodium (`<NA>`, mg/100 g, 0 decimals).}
#'   \item{potassium}{Potassium (`<K>`, mg/100 g, 0 decimals).}
#'   \item{carotene_equivalents}{Total beta-carotene equivalents (`<CARTBQ>`, ug/100 g, 0 decimals; not published for Group S).}
#'   \item{vitamin_a}{Total vitamin A retinol equivalents (`<VITA>`, ug/100 g, 0 decimals).}
#'   \item{thiamin}{Thiamin / vitamin B1 (`<THIA>`, mg/100 g, 2 decimals).}
#'   \item{riboflavin}{Riboflavin / vitamin B2 (`<RIBF>`, mg/100 g, 2 decimals).}
#'   \item{niacin}{Niacin / vitamin B3 (`<NIA>`, mg/100 g, 2 decimals).}
#'   \item{vitamin_c}{Vitamin C / ascorbic acid (`<VITC>`, mg/100 g, 2 decimals).}
#'   \item{folate}{Folic acid (`Acido folico` / `<FOLAC>`, ug/100 g, 0 decimals).}
#'   \item{data_origin}{Methodological origin of the record (CENAN analysis/compilation, foreign table imputation, ENCONUT survey, or lab analysis).}
#'   \item{source_note}{Specific footnote text when marked with asterisks (`NA` otherwise).}
#'   \item{pdf_page}{Page number (`16`--`185`) in the official 187-page INS/CENAN PDF.}
#' }
#'
#' @details
#' Special values follow official TPCA 2023 conventions (PDF p. 12):
#' - `0` (`0`, `0.0`, `0.00`): The nutrient is absent or present in trace
#'   amounts below the analytical limit of detection.
#' - `NA` (bullet symbol in PDF): The value was not reported or not determined.
#'   Missing values are never replaced with zero.
#'
#' @source
#' Reyes Garcia, M. M., Gomez Sanchez Prieto, V. I., & Espinoza Barrientos, C. M.
#' (2023). *Tablas peruanas de composicion de alimentos* (11a ed. digital, marzo
#' 2025). Lima: Ministerio de Salud, Instituto Nacional de Salud, Centro Nacional
#' de Alimentacion, Nutricion y Vida Saludable. ISBN 978-612-310-178-7.
#' Available free of charge from the INS portal (<https://www.gob.pe/ins>).
#'
#' @examples
#' head(tpca2023[, c("food_code", "food_name_clean", "energy_kcal", "protein", "iron")])
"tpca2023"

#' Catalog of Individual Peruvian Foods (Groups A to U)
#'
#' @description
#' Catalog of the 1,125 individual foods across the 14 food groups (Groups A--U)
#' of the 2023 Peruvian Food Composition Tables, linked directly to [tpca2023]
#' without duplicating the 22 nutrient columns.
#'
#' @format A tibble with 1,125 rows and 13 variables (`record_id`, `food_code`,
#' `food_code_norm`, `food_name`, `food_name_clean`, `food_group_code`,
#' `food_group`, `is_imputed`, `data_origin`, `source_note`,
#' `n_nutrients_reported`, `pct_completeness`, `pdf_page`).
#'
#' @source Reyes Garcia et al. (2023), INS/MINSA/CENAN (ISBN 978-612-310-178-7).
#' @examples
#' head(tpca_foods)
"tpca_foods"

#' Catalog of Prepared Foods and Dishes (Group S)
#'
#' @description
#' Catalog of the 567 unique prepared foods and dishes in Group S (*Alimentos
#' preparados*) of the 2023 Peruvian Food Composition Tables, summarizing the
#' 1,103 socioeconomic-stratum (ENCONUT INEI-CENAN) and laboratory-analyzed
#' records stored in [tpca2023].
#'
#' @format A tibble with 567 rows and 13 variables (`food_code`,
#' `food_code_norm`, `subgroup_code`, `subgroup`, `food_name`,
#' `food_name_clean`, `n_records`, `n_strata`, `strata_available`,
#' `data_origin`, `source_note`, `mean_nutrients_reported`, `pdf_page_start`,
#' `pdf_page_end`).
#'
#' @source Reyes Garcia et al. (2023), INS/MINSA/CENAN (ISBN 978-612-310-178-7).
#' @examples
#' head(tpca_preparations)
"tpca_preparations"

#' Food and Preparation Groups in TPCA 2023
#'
#' @description
#' Official classification, bilingual descriptions, validated counts, and PDF
#' page ranges for the 14 food groups (A--U) and Group S (*Alimentos preparados*)
#' from Table 1 (page 5) of the 2023 Peruvian Food Composition Tables.
#'
#' @format A tibble with 15 rows and 12 variables.
#' @source Reyes Garcia et al. (2023), INS/MINSA/CENAN, Table 1, p. 5.
#' @examples
#' tpca_groups[, c("food_group_code", "food_group", "n_unique_codes", "n_records")]
"tpca_groups"

#' Dictionary of Nutritional Components and FAO/INFOODS Identifiers
#'
#' @description
#' Bilingual metadata dictionary for all 22 nutritional components reported in
#' the 2023 Peruvian Food Composition Tables, including original Spanish names,
#' standardized English `snake_case` names, units, Table 6 decimal precision,
#' FAO/INFOODS tagnames, analytical methods, special value interpretations, and
#' empirical completeness across foods and preparations.
#'
#' @format A tibble with 22 rows and 23 variables.
#' @source Reyes Garcia et al. (2023), INS/MINSA/CENAN, Tables 3 and 6, pp. 7, 10.
#' @examples
#' tpca_components[, c("variable_name", "spanish_name", "unit", "infoods_tagname")]
"tpca_components"

#' Source Bibliographic, Institutional, and Attribution Metadata
#'
#' @description
#' Named list containing verified bibliographic data, authors, responsible
#' institutions, edition, ISBN, Biblioteca Nacional del Peru legal deposit,
#' reproduction authorization, SHA-256 source checksums, and institutional
#' independence disclaimers for the 2023 Peruvian Food Composition Tables and
#' `PeruFoodComp`.
#'
#' @format A named list with 17 elements.
#' @source Reyes Garcia et al. (2023), INS/MINSA/CENAN, p. 2.
#' @examples
#' tpca_metadata$official_reference_apa
"tpca_metadata"

#' Specific Atwater Energy Conversion Factors (TPCA 2023 Table 4)
#'
#' @description
#' Food-specific Atwater energy conversion factors (in kcal/g and kJ/g for
#' protein, fat, and total carbohydrate) transcribed verbatim from Table 4
#' (page 8) of the 2023 Peruvian Food Composition Tables (originally adapted
#' from FAO Food and Nutrition Paper No. 77, 2005).
#'
#' @format A tibble with 27 rows and 11 variables.
#' @source Reyes Garcia et al. (2023), INS/MINSA/CENAN, Table 4, p. 8; FAO (2005).
#' @examples
#' head(tpca_atwater)
"tpca_atwater"

#' Nitrogen-to-Protein and Nutritional Conversion Factors (TPCA 2023 Table 5 & Page 7)
#'
#' @description
#' Conversion factors published in the 2023 Peruvian Food Composition Tables,
#' including food-specific Kjeldahl nitrogen-to-protein factors from Table 5
#' (page 8; Jones, 1941), energy unit conversion (`1 kcal = 4.184 kJ`), general
#' Atwater reference factors, and provitamin A carotenoid equivalence factors
#' (page 7).
#'
#' @format A tibble with 21 rows and 9 variables.
#' @source Reyes Garcia et al. (2023), INS/MINSA/CENAN, pp. 7--8; Jones (1941).
#' @examples
#' tpca_conversion[, c("factor_type", "item_en", "factor_value", "from_unit", "to_unit")]
"tpca_conversion"
