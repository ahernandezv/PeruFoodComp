# ==============================================================================
# 01_verify_hashes_and_audit.R
# Comprehensive source verification and cell-by-cell audit of the 2023 Peruvian
# Food Composition Tables (Excel extraction vs. original INS/CENAN PDF).
# ==============================================================================

options(encoding = "UTF-8", stringsAsFactors = FALSE, scipen = 999)

suppressPackageStartupMessages({
  library(readxl)
  library(openxlsx)
  library(pdftools)
  library(dplyr)
  library(tidyr)
  library(tibble)
  library(stringr)
  library(digest)
})

xlsx_orig <- "archivos_fuente/Tablas_Peruanas_Composicion_Alimentos_A_S.xlsx"
pdf_orig  <- "archivos_fuente/tpca-2025-2.pdf"
xlsx_copy <- "data-raw/original/Tablas_Peruanas_Composicion_Alimentos_A_S.xlsx"
pdf_copy  <- "data-raw/original/tpca-2025-2.pdf"

# 1. Verify SHA-256 integrity of original files and preserved copies -----------
hash_xlsx_orig <- digest(file = xlsx_orig, algo = "sha256")
hash_pdf_orig  <- digest(file = pdf_orig,  algo = "sha256")
hash_xlsx_copy <- digest(file = xlsx_copy, algo = "sha256")
hash_pdf_copy  <- digest(file = pdf_copy,  algo = "sha256")

stopifnot(
  identical(hash_xlsx_orig, hash_xlsx_copy),
  identical(hash_pdf_orig,  hash_pdf_copy)
)

cat("SHA-256 verified:\n")
cat("  Excel:", hash_xlsx_orig, "\n")
cat("  PDF  :", hash_pdf_orig, "\n")

# 2. Define canonical variable mapping & Table 6 decimal precision -------------
nutrient_specs <- tribble(
  ~col_idx_cons, ~var_name,               ~spanish_name,                              ~infoods_tag,    ~unit,  ~decimals, ~category,
  6L,            "energy_kcal",           "Energía (kcal)",                           "ENERC_KCAL",    "kcal", 0L,        "Energy",
  7L,            "energy_kj",             "Energía (kJ)",                             "ENERC_KJ",      "kJ",   0L,        "Energy",
  8L,            "water",                 "Agua",                                     "WATER",         "g",    1L,        "Macronutrients",
  9L,            "protein",               "Proteínas",                                "PROCNT",        "g",    1L,        "Macronutrients",
  10L,           "fat",                   "Grasa total",                              "FAT",           "g",    1L,        "Macronutrients",
  11L,           "carbohydrate_total",    "Carbohidratos totales",                    "CHOCDF",        "g",    1L,        "Macronutrients",
  12L,           "carbohydrate_available","Carbohidratos disponibles",                "CHOAVL",        "g",    1L,        "Macronutrients",
  13L,           "fiber",                 "Fibra dietaria",                           "FIBTG",         "g",    1L,        "Macronutrients",
  14L,           "ash",                   "Cenizas",                                  "ASH",           "g",    1L,        "Macronutrients",
  15L,           "calcium",               "Calcio",                                   "CA",            "mg",   0L,        "Minerals",
  16L,           "phosphorus",            "Fósforo",                                  "P",             "mg",   0L,        "Minerals",
  17L,           "zinc",                  "Zinc",                                     "ZN",            "mg",   2L,        "Minerals",
  18L,           "iron",                  "Hierro",                                   "FE",            "mg",   2L,        "Minerals",
  19L,           "sodium",                "Sodio",                                    "NA",            "mg",   0L,        "Minerals",
  20L,           "potassium",             "Potasio",                                  "K",             "mg",   0L,        "Minerals",
  21L,           "beta_carotene_eq",      "β caroteno equivalentes totales",          "CARTBQ",        "ug",   0L,        "Vitamins",
  22L,           "vitamin_a",             "Vitamina A equivalentes totales",          "VITA",          "ug",   0L,        "Vitamins",
  23L,           "thiamin",               "Tiamina",                                  "THIA",          "mg",   2L,        "Vitamins",
  24L,           "riboflavin",            "Riboflavina",                              "RIBF",          "mg",   2L,        "Vitamins",
  25L,           "niacin",                "Niacina",                                  "NIA",           "mg",   2L,        "Vitamins",
  26L,           "vitamin_c",             "Vitamina C",                               "VITC",          "mg",   2L,        "Vitamins",
  27L,           "folate",                "Ácido fólico",                             "FOLAC",         "ug",   0L,        "Vitamins"
)

# Official Table 1 counts from PDF page 5
official_group_counts <- tribble(
  ~food_group_code, ~official_group_name_pdf,                  ~expected_unique_codes, ~sheet_name,
  "A",              "Cereales y derivados",                    198L,                   "A - Cereales",
  "B",              "Verduras, hortalizas y derivados",        133L,                   "B - Verduras",
  "C",              "Frutas y derivados",                      170L,                   "C - Frutas",
  "D",              "Grasas, aceites y oleaginosas",            49L,                   "D - Grasas",
  "E",              "Pescados y mariscos",                     103L,                   "E - Pescados",
  "F",              "Carnes y derivados",                      134L,                   "F - Carnes",
  "G",              "Leche y derivados",                        38L,                   "G - Leches",
  "H",              "Bebidas (alcohólicas y analcohólicas)",    32L,                   "H - Bebidas",
  "J",              "Huevos y derivados",                       16L,                   "J - Huevos",
  "K",              "Productos azucarados",                      8L,                   "K - Azucarados",
  "L",              "Misceláneos",                              51L,                   "L - Misceláneos",
  "Q",              "Alimentos infantiles",                     18L,                   "Q - Infantiles",
  "T",              "Leguminosas y derivados",                  88L,                   "T - Leguminosas",
  "U",              "Tubérculos, raíces y derivados",           87L,                   "U - Tubérculos",
  "S",              "Alimentos preparados",                    567L,                   "S - Preparados"
)

# 3. Read Excel sheets and verify internal Excel consistency -------------------
raw_cons <- suppressMessages(read_excel(xlsx_copy, sheet = "Consolidado (A-S)", col_types = "text"))
cons_df <- raw_cons[4:nrow(raw_cons), ]
names(cons_df) <- c(
  "food_group_code", "food_group", "subgroup", "food_code", "food_name",
  nutrient_specs$var_name,
  "stratum", "source_note", "pdf_page"
)
cons_df$excel_row <- seq_len(nrow(cons_df)) + 3L

cat(sprintf("Consolidado (A-S) data rows: %d | Unique codes: %d\n",
            nrow(cons_df), length(unique(cons_df$food_code))))

# Check Alimentos (A-U) vs Consolidado (A-S)
raw_alim <- suppressMessages(read_excel(xlsx_copy, sheet = "Alimentos (A-U)", col_types = "text"))
alim_df <- raw_alim[4:nrow(raw_alim), ]
names(alim_df) <- c("food_group", "food_code", "food_name", nutrient_specs$var_name, "source_note", "pdf_page")

cons_au <- cons_df %>% filter(food_group_code != "S")
sheet_mismatches_au <- 0L
for (cn in names(alim_df)) {
  v1 <- ifelse(is.na(cons_au[[cn]]), "", cons_au[[cn]])
  v2 <- ifelse(is.na(alim_df[[cn]]), "", alim_df[[cn]])
  sheet_mismatches_au <- sheet_mismatches_au + sum(v1 != v2)
}

# Check S - Preparados vs Consolidado (A-S)
raw_prep <- suppressMessages(read_excel(xlsx_copy, sheet = "S - Preparados", col_types = "text"))
prep_df <- raw_prep[4:nrow(raw_prep), ]
prep_nut_names <- setdiff(nutrient_specs$var_name, "beta_carotene_eq")
names(prep_df) <- c("subgroup", "food_code", "food_name", prep_nut_names, "stratum", "source_note", "pdf_page")

cons_s <- cons_df %>% filter(food_group_code == "S")
sheet_mismatches_s <- 0L
for (cn in names(prep_df)) {
  v1 <- ifelse(is.na(cons_s[[cn]]), "", cons_s[[cn]])
  v2 <- ifelse(is.na(prep_df[[cn]]), "", prep_df[[cn]])
  sheet_mismatches_s <- sheet_mismatches_s + sum(v1 != v2)
}

# Check 14 individual group sheets vs Consolidado (A-S)
sheet_mismatches_indiv <- 0L
for (i in seq_len(14)) {
  gcode <- official_group_counts$food_group_code[i]
  sname <- official_group_counts$sheet_name[i]
  gdf_raw <- suppressMessages(read_excel(xlsx_copy, sheet = sname, col_types = "text"))
  gdf <- gdf_raw[4:nrow(gdf_raw), ]
  names(gdf) <- c("food_code", "food_name", nutrient_specs$var_name, "source_note", "pdf_page")
  cg <- cons_df %>% filter(food_group_code == gcode)
  for (cn in names(gdf)) {
    v1 <- ifelse(is.na(cg[[cn]]), "", cg[[cn]])
    v2 <- ifelse(is.na(gdf[[cn]]), "", gdf[[cn]])
    sheet_mismatches_indiv <- sheet_mismatches_indiv + sum(v1 != v2)
  }
}

cat(sprintf("Internal Excel sheet mismatches: Alimentos(A-U)=%d, S-Preparados=%d, 14 Group Sheets=%d\n",
            sheet_mismatches_au, sheet_mismatches_s, sheet_mismatches_indiv))

# 4. Independent coordinate-based extraction of ALL table rows from PDF --------
pdf_pages_data <- pdf_data(pdf_copy)

extract_pdf_table_page <- function(page_num) {
  dp <- pdf_pages_data[[page_num]]
  is_group_s <- page_num >= 106L

  # Locate unit row ('kcal', 'kJ', 'g', 'mg', 'µg') around y in [120, 140]
  unit_tokens <- dp %>%
    filter(y >= 118, y <= 142, text %in% c("kcal", "kJ", "g", "mg", "µg", "μg")) %>%
    arrange(x)

  col_centers <- unit_tokens$x + unit_tokens$width / 2
  if (is_group_s) {
    # 21 nutrient columns + ESTRATO column
    estrato_hdr <- dp %>% filter(y >= 98, y <= 118, text == "ESTRATO")
    estrato_center <- if (nrow(estrato_hdr) > 0) estrato_hdr$x[1] + estrato_hdr$width[1] / 2 else 826
    col_centers <- c(col_centers, estrato_center)
    col_names <- c(setdiff(nutrient_specs$var_name, "beta_carotene_eq"), "stratum")
  } else {
    col_names <- nutrient_specs$var_name
  }

  if (length(col_centers) != length(col_names)) {
    stop(sprintf("Page %d: Expected %d column centers, got %d",
                 page_num, length(col_names), length(col_centers)))
  }

  # Find bottom cutoff before footnotes / page footer
  # Page footer is around y >= 550; footnotes start with '*' or 'NOTA:' at x < 100 and y > 160
  fn_tokens <- dp %>%
    filter(y > 155, x < 85, grepl("^\\*+[A-Za-zÁÉÍÓÚ]|^NOTA:", text))
  y_max <- if (nrow(fn_tokens) > 0) min(fn_tokens$y) - 3 else 548

  # Numeric / bullet tokens belong to data columns (x between 192 and 840)
  val_tokens <- dp %>%
    filter(y > 140, y < y_max, x >= 192, x <= 840) %>%
    # Exclude subgroup banner words if any appear in x >= 192 (subgroups are at x < 192, e.g. BEBIDAS PARA DESAYUNO)
    filter(grepl("^[0-9]+(\\.[0-9]+)?$|^•$|^[A-E]$", text)) %>%
    arrange(y, x)

  if (nrow(val_tokens) == 0) return(tibble())

  # Cluster val_tokens into horizontal rows by y (gap > 6 px starts a new row)
  y_vals <- val_tokens$y
  row_grp <- cumsum(c(1L, diff(y_vals) > 6))
  val_tokens$row_grp <- row_grp

  row_summaries <- val_tokens %>%
    group_by(row_grp) %>%
    summarise(y_mean = mean(y), n_tok = n(), .groups = "drop") %>%
    filter(n_tok >= 15) # Genuine nutrient data rows always have 21 or 22 values/bullets

  out_rows <- vector("list", nrow(row_summaries))
  for (r in seq_len(nrow(row_summaries))) {
    rg <- row_summaries$row_grp[r]
    ym <- row_summaries$y_mean[r]
    rtoks <- val_tokens %>% filter(row_grp == rg)

    vals <- rep(NA_character_, length(col_names))
    names(vals) <- col_names
    for (k in seq_len(nrow(rtoks))) {
      tx_center <- rtoks$x[k] + rtoks$width[k] / 2
      best_col <- which.min(abs(col_centers - tx_center))
      vals[best_col] <- rtoks$text[k]
    }
    vals["pdf_page"] <- as.character(page_num)
    vals["y_pos"] <- as.character(round(ym, 1))
    out_rows[[r]] <- as_tibble_row(vals)
  }
  bind_rows(out_rows)
}

table_pages <- c(16:104, 106:185)
pdf_extracted <- bind_rows(lapply(table_pages, extract_pdf_table_page))
cat(sprintf("Independent PDF coordinate extraction rows: %d (Excel rows: %d)\n",
            nrow(pdf_extracted), nrow(cons_df)))

stopifnot(nrow(pdf_extracted) == nrow(cons_df))

# 5. Cell-by-cell comparison between Excel and PDF -----------------------------
pdf_vs_excel_diffs <- list()
ieee_float_cells <- 0L

for (j in seq_len(nrow(nutrient_specs))) {
  vname <- nutrient_specs$var_name[j]
  decs  <- nutrient_specs$decimals[j]

  ex_vec  <- cons_df[[vname]]
  pdf_vec <- if (vname %in% names(pdf_extracted)) pdf_extracted[[vname]] else rep(NA_character_, nrow(cons_df))

  # Count IEEE-754 long float strings in Excel
  is_num_ex <- !is.na(ex_vec) & ex_vec != "•"
  ieee_float_cells <- ieee_float_cells + sum(is_num_ex & nchar(ex_vec) > 8)

  # Compare page numbers first on j == 1
  if (j == 1L) {
    pg_mismatch <- which(cons_df$pdf_page != pdf_extracted$pdf_page)
    cat("PDF page number mismatches:", length(pg_mismatch), "\n")
  }

  # Normalize both to compare semantic equality:
  # - "•" vs "•"
  # - NA (Group S beta_carotene_eq) vs NA
  # - numeric rounded to Table 6 decimals vs numeric in PDF
  for (i in seq_len(nrow(cons_df))) {
    ev <- ex_vec[i]
    pv <- pdf_vec[i]

    if (is.na(ev) && is.na(pv)) next
    if (!is.na(ev) && !is.na(pv) && ev == "•" && pv == "•") next

    ev_num <- suppressWarnings(as.numeric(ev))
    pv_num <- suppressWarnings(as.numeric(pv))

    if (!is.na(ev_num) && !is.na(pv_num)) {
      if (abs(round(ev_num, decs) - pv_num) > 1e-9) {
        pdf_vs_excel_diffs[[length(pdf_vs_excel_diffs) + 1L]] <- tibble(
          row_id = i,
          food_code = cons_df$food_code[i],
          stratum = cons_df$stratum[i],
          food_name = cons_df$food_name[i],
          variable = vname,
          pdf_value = pv,
          excel_value = ev,
          pdf_page = as.integer(cons_df$pdf_page[i])
        )
      }
    } else {
      pdf_vs_excel_diffs[[length(pdf_vs_excel_diffs) + 1L]] <- tibble(
        row_id = i,
        food_code = cons_df$food_code[i],
        stratum = cons_df$stratum[i],
        food_name = cons_df$food_name[i],
        variable = vname,
        pdf_value = ifelse(is.na(pv), "<NA>", pv),
        excel_value = ifelse(is.na(ev), "<NA>", ev),
        pdf_page = as.integer(cons_df$pdf_page[i])
      )
    }
  }
}

# Also check stratum column for Group S
s_idx <- which(cons_df$food_group_code == "S")
stratum_mismatches <- sum(cons_df$stratum[s_idx] != pdf_extracted$stratum[s_idx], na.rm = TRUE)

pdf_vs_excel_diffs_df <- bind_rows(pdf_vs_excel_diffs)
cat(sprintf("Cell-by-cell PDF vs Excel nutrient mismatches (across all %d x 22 = %d cells): %d\n",
            nrow(cons_df), nrow(cons_df) * 22L, nrow(pdf_vs_excel_diffs_df)))
cat("Stratum mismatches in Group S:", stratum_mismatches, "\n")
cat("IEEE-754 float artifact cells in Excel:", ieee_float_cells, "\n")
if (nrow(pdf_vs_excel_diffs_df) > 0) {
  print(as.data.frame(pdf_vs_excel_diffs_df))
}

# 6. Parse numeric dataset (preserving NA vs 0, rounding IEEE floats to Table 6)
num_df <- cons_df
for (j in seq_len(nrow(nutrient_specs))) {
  vname <- nutrient_specs$var_name[j]
  decs  <- nutrient_specs$decimals[j]
  raw_v <- cons_df[[vname]]
  parsed_v <- ifelse(is.na(raw_v) | raw_v == "•", NA_real_, round(suppressWarnings(as.numeric(raw_v)), decs))
  num_df[[vname]] <- parsed_v
}

# 7. Comprehensive Internal & Nutritional Consistency Audit --------------------
discrepancies <- list()
add_disc <- function(df_sub, variable, orig_val, found_val, dtype, action, justif) {
  if (nrow(df_sub) == 0) return(NULL)
  tibble(
    food_code        = df_sub$food_code,
    stratum          = ifelse(is.na(df_sub$stratum) | df_sub$stratum == "•", NA_character_, df_sub$stratum),
    food_name        = df_sub$food_name,
    food_group_code  = df_sub$food_group_code,
    variable         = variable,
    original_value   = as.character(orig_val),
    found_value      = as.character(found_val),
    discrepancy_type = dtype,
    pdf_page         = as.integer(df_sub$pdf_page),
    action_taken     = action,
    justification    = justif
  )
}

# 7A. Excel IEEE-754 floating-point representation artifacts (logged summary + affected cells)
for (j in seq_len(nrow(nutrient_specs))) {
  vname <- nutrient_specs$var_name[j]
  decs  <- nutrient_specs$decimals[j]
  raw_v <- cons_df[[vname]]
  idx_ieee <- which(!is.na(raw_v) & raw_v != "•" & nchar(raw_v) > 8)
  if (length(idx_ieee) > 0) {
    sub <- cons_df[idx_ieee, ]
    discrepancies[[length(discrepancies) + 1L]] <- add_disc(
      sub,
      variable   = vname,
      orig_val   = sprintf("%.*f", decs, num_df[[vname]][idx_ieee]),
      found_val  = raw_v[idx_ieee],
      dtype      = "Excel IEEE-754 floating-point artifact",
      action     = sprintf("Rounded to official Table 6 precision (%d decimal places); matches printed PDF exactly", decs),
      justif     = "Binary floating-point serialization in Excel XML stored e.g. 9.199999999999999 for printed PDF value 9.2."
    )
  }
}

# 7B. Energy unit consistency: energy_kj vs round(energy_kcal * 4.184)
# PDF Page 7 states: "Calculada al multiplicar las kcal por 4,184 expresada en kilojulios (kJ)"
e_sub <- num_df %>%
  filter(!is.na(energy_kcal), !is.na(energy_kj)) %>%
  mutate(expected_kj = round(energy_kcal * 4.184),
         kj_diff = energy_kj - expected_kj) %>%
  filter(abs(kj_diff) > 2)

cat("Energy kcal vs kJ discrepancies (|diff| > 2 kJ):", nrow(e_sub), "\n")
if (nrow(e_sub) > 0) {
  print(as.data.frame(e_sub %>% select(food_code, stratum, food_name, energy_kcal, energy_kj, expected_kj, kj_diff, pdf_page)))
  discrepancies[[length(discrepancies) + 1L]] <- add_disc(
    e_sub,
    variable   = "energy_kj",
    orig_val   = paste0(e_sub$energy_kj, " kJ (with ", e_sub$energy_kcal, " kcal)"),
    found_val  = paste0("Expected ", e_sub$expected_kj, " kJ (diff = ", sprintf("%+d", e_sub$kj_diff), " kJ)"),
    dtype      = "Energy unit conversion inconsistency (kcal vs kJ)",
    action     = "Retained official published value unchanged; flagged in data_check_energy() and audit log",
    justif     = "Values appear identically in both the official INS/CENAN PDF and Excel; official values must not be silently altered."
  )
}

# 7C. Carbohydrate balance consistency: carbohydrate_total vs carbohydrate_available + fiber
c_sub1 <- num_df %>%
  filter(!is.na(carbohydrate_total), !is.na(carbohydrate_available), is.na(fiber) | !is.na(fiber)) %>%
  filter(carbohydrate_available - carbohydrate_total > 0.05)

cat("Records where carbohydrate_available > carbohydrate_total:", nrow(c_sub1), "\n")
if (nrow(c_sub1) > 0) {
  print(as.data.frame(c_sub1 %>% select(food_code, stratum, food_name, carbohydrate_total, carbohydrate_available, fiber, pdf_page)))
  discrepancies[[length(discrepancies) + 1L]] <- add_disc(
    c_sub1,
    variable   = "carbohydrate_available",
    orig_val   = sprintf("total=%.1f, avail=%.1f, fiber=%s", c_sub1$carbohydrate_total, c_sub1$carbohydrate_available, ifelse(is.na(c_sub1$fiber), "NA", sprintf("%.1f", c_sub1$fiber))),
    found_val  = sprintf("avail exceeds total by +%.1f g", c_sub1$carbohydrate_available - c_sub1$carbohydrate_total),
    dtype      = "Available carbohydrates exceed total carbohydrates",
    action     = "Retained official published values unchanged; flagged in data_validate() and audit log",
    justif     = "Verified directly in official INS/CENAN PDF; reflects rounding or compilation artifact in primary publication."
  )
}

c_sub2 <- num_df %>%
  filter(!is.na(carbohydrate_total), !is.na(carbohydrate_available), !is.na(fiber)) %>%
  filter(!(carbohydrate_available - carbohydrate_total > 0.05)) %>%
  mutate(expected_avail = round(carbohydrate_total - fiber, 1),
         carb_diff = round(carbohydrate_available - expected_avail, 1)) %>%
  filter(abs(carb_diff) > 0.2)

cat("Records where |carbohydrate_available - (carbohydrate_total - fiber)| > 0.2 g:", nrow(c_sub2), "\n")
if (nrow(c_sub2) > 0) {
  print(as.data.frame(head(c_sub2 %>% select(food_code, stratum, food_name, carbohydrate_total, carbohydrate_available, fiber, expected_avail, carb_diff, pdf_page), 25)))
  discrepancies[[length(discrepancies) + 1L]] <- add_disc(
    c_sub2,
    variable   = "carbohydrate_total / carbohydrate_available / fiber",
    orig_val   = sprintf("total=%.1f, avail=%.1f, fiber=%.1f", c_sub2$carbohydrate_total, c_sub2$carbohydrate_available, c_sub2$fiber),
    found_val  = sprintf("total - fiber = %.1f (diff = %+.1f g)", c_sub2$expected_avail, c_sub2$carb_diff),
    dtype      = "Carbohydrate mass-balance discrepancy (total != available + fiber)",
    action     = "Retained official published values unchanged; documented in audit log and data_validate()",
    justif     = "Verified directly in official INS/CENAN PDF; in several ENCONUT preparations or compiled items available CHO and dietary fiber were determined/summed independently."
  )
}

# 7D. Proximate sum consistency: water + protein + fat + carbohydrate_total + ash vs 100 g
p_sub <- num_df %>%
  filter(!is.na(water), !is.na(protein), !is.na(fat), !is.na(carbohydrate_total), !is.na(ash)) %>%
  mutate(prox_sum = round(water + protein + fat + carbohydrate_total + ash, 1),
         prox_diff = round(prox_sum - 100, 1)) %>%
  filter(prox_sum < 95.0 | prox_sum > 105.0)

cat("Records with proximate sum < 95 g or > 105 g per 100 g:", nrow(p_sub), "\n")
cat("  By group:\n")
print(table(p_sub$food_group_code))
if (nrow(p_sub) > 0) {
  print(as.data.frame(head(p_sub %>% filter(food_group_code != "S") %>% select(food_code, food_name, water, protein, fat, carbohydrate_total, ash, prox_sum, pdf_page), 25)))
  print(as.data.frame(head(p_sub %>% filter(food_group_code == "S" & prox_sum > 105) %>% select(food_code, stratum, food_name, water, protein, fat, carbohydrate_total, ash, prox_sum, pdf_page), 25)))
  discrepancies[[length(discrepancies) + 1L]] <- add_disc(
    p_sub,
    variable   = "water + protein + fat + carbohydrate_total + ash",
    orig_val   = sprintf("Sum = %.1f g/100 g (water=%.1f, prot=%.1f, fat=%.1f, cho=%.1f, ash=%.1f)",
                         p_sub$prox_sum, p_sub$water, p_sub$protein, p_sub$fat, p_sub$carbohydrate_total, p_sub$ash),
    found_val  = sprintf("Deviation from 100 g: %+.1f g", p_sub$prox_diff),
    dtype      = ifelse(p_sub$food_group_code == "H",
                        "Proximate sum < 100 g due to uncolumed ethanol in alcoholic beverage",
                        "Proximate sum deviates from 100 g/100 g (<95 or >105 g)"),
    action     = "Retained official published values unchanged; flagged in data_validate()",
    justif     = ifelse(p_sub$food_group_code == "H",
                        "TPCA calculates total CHO deducting alcohol, which is not reported as a separate column.",
                        "Verified directly against official INS/CENAN PDF; reflects recipe water evaporation/reconstitution accounting in ENCONUT survey or legacy compilation.")
  )
}

# 7E. Any single proximate > 100 g or any negative value
neg_or_gt100 <- list()
prox_vars <- c("water", "protein", "fat", "carbohydrate_total", "carbohydrate_available", "fiber", "ash")
for (v in nutrient_specs$var_name) {
  idx_neg <- which(!is.na(num_df[[v]]) & num_df[[v]] < 0)
  if (length(idx_neg) > 0) {
    neg_or_gt100[[length(neg_or_gt100) + 1L]] <- add_disc(
      num_df[idx_neg, ], v, num_df[[v]][idx_neg], "< 0", "Negative nutrient value",
      "Retained official value; flagged", "Checked against official PDF."
    )
  }
  if (v %in% prox_vars) {
    idx_gt <- which(!is.na(num_df[[v]]) & num_df[[v]] > 100)
    if (length(idx_gt) > 0) {
      neg_or_gt100[[length(neg_or_gt100) + 1L]] <- add_disc(
        num_df[idx_gt, ], v, num_df[[v]][idx_gt], "> 100 g/100 g", "Proximate exceeds 100 g/100 g",
        "Retained official value; flagged", "Checked against official PDF."
      )
    }
  }
}
cat("Negative or proximate > 100 g count:", length(neg_or_gt100), "\n")
if (length(neg_or_gt100) > 0) {
  print(bind_rows(neg_or_gt100))
  discrepancies <- c(discrepancies, neg_or_gt100)
}

# 7F. Check duplicate codes & duplicate food names across different codes
dup_au_codes <- num_df %>% filter(food_group_code != "S") %>% count(food_code) %>% filter(n > 1)
dup_s_code_stratum <- num_df %>% filter(food_group_code == "S") %>% count(food_code, stratum) %>% filter(n > 1)
cat("Duplicate codes in A-U:", nrow(dup_au_codes), "| Duplicate (code, stratum) in S:", nrow(dup_s_code_stratum), "\n")

dup_names_diff_code <- num_df %>%
  group_by(food_group_code, food_code, food_name) %>%
  summarise(pdf_page = min(as.integer(pdf_page)), .groups = "drop") %>%
  group_by(food_name) %>%
  filter(n() > 1) %>%
  ungroup() %>%
  arrange(food_name, food_code)

cat("Identical food_name assigned to multiple distinct food_code values:", nrow(dup_names_diff_code), "\n")
if (nrow(dup_names_diff_code) > 0) {
  print(as.data.frame(dup_names_diff_code))
  discrepancies[[length(discrepancies) + 1L]] <- tibble(
    food_code        = dup_names_diff_code$food_code,
    stratum          = NA_character_,
    food_name        = dup_names_diff_code$food_name,
    food_group_code  = dup_names_diff_code$food_group_code,
    variable         = "food_name",
    original_value   = dup_names_diff_code$food_name,
    found_value      = paste0("Shared exact name across multiple codes (code ", dup_names_diff_code$food_code, ")"),
    discrepancy_type = "Duplicate food name across distinct official codes",
    pdf_page         = as.integer(dup_names_diff_code$pdf_page),
    action_taken     = "Preserved both official records and codes intact; food_search() and data_duplicates() surface disambiguating codes and profiles",
    justification    = "Official TPCA 2023 assigns distinct codes to separate analytical entries sharing the same Spanish label."
  )
}

# 7G. Energy Atwater plausibility check (reported energy_kcal vs general Atwater 4-9-4)
atw_sub <- num_df %>%
  filter(!is.na(energy_kcal), !is.na(protein), !is.na(fat), !is.na(carbohydrate_total)) %>%
  mutate(
    cho_used = ifelse(!is.na(fiber) & !is.na(carbohydrate_available), carbohydrate_available, carbohydrate_total),
    atwater_general = round(4 * protein + 9 * fat + 4 * cho_used + ifelse(!is.na(fiber) & !is.na(carbohydrate_available), 2 * fiber, 0)),
    atwater_no_fib  = round(4 * protein + 9 * fat + 4 * cho_used),
    min_diff = pmin(abs(energy_kcal - atwater_general), abs(energy_kcal - atwater_no_fib))
  ) %>%
  filter(min_diff > 35 & (min_diff / pmax(energy_kcal, 1)) > 0.20)

cat("Records with >35 kcal AND >20% deviation from general Atwater (expected in specific Atwater / alcoholic items / anomalies):", nrow(atw_sub), "\n")
if (nrow(atw_sub) > 0) {
  print(as.data.frame(head(atw_sub %>% select(food_code, stratum, food_name, food_group_code, energy_kcal, protein, fat, carbohydrate_total, carbohydrate_available, fiber, atwater_no_fib, min_diff, pdf_page), 30)))
  discrepancies[[length(discrepancies) + 1L]] <- add_disc(
    atw_sub,
    variable   = "energy_kcal",
    orig_val   = paste0(atw_sub$energy_kcal, " kcal"),
    found_val  = paste0("General Atwater = ", atw_sub$atwater_no_fib, " kcal (diff = ", sprintf("%+d", atw_sub$energy_kcal - atw_sub$atwater_no_fib), " kcal)"),
    dtype      = ifelse(atw_sub$food_group_code == "H",
                        "Energy exceeds macronutrient Atwater sum due to ethanol content (7 kcal/g)",
                        "Large divergence (>35 kcal and >20%) between reported energy_kcal and general Atwater estimate"),
    action     = "Retained official published energy_kcal; food_energy() differentiates reported vs Atwater-estimated energy",
    justif     = ifelse(atw_sub$food_group_code == "H",
                        "Alcoholic beverages include ethanol energy (~7 kcal/g) not shown as a separate nutrient column.",
                        "TPCA 2023 uses food-specific FAO Atwater factors (Table 4) or compiled survey energy values verified in official PDF.")
  )
}

all_disc_df <- bind_rows(discrepancies)
cat("\n=== DISCREPANCY SUMMARY BY TYPE ===\n")
print(as.data.frame(all_disc_df %>% count(discrepancy_type, sort = TRUE)))

# Save intermediate audit summary RDS for 02_build_datasets.R and 03_render_audit_report.R
saveRDS(
  list(
    hashes = list(excel = hash_xlsx_orig, pdf = hash_pdf_orig),
    nutrient_specs = nutrient_specs,
    official_group_counts = official_group_counts,
    cons_raw = cons_df,
    num_df = num_df,
    pdf_extracted = pdf_extracted,
    pdf_vs_excel_diffs = pdf_vs_excel_diffs_df,
    sheet_mismatches = list(au = sheet_mismatches_au, s = sheet_mismatches_s, indiv = sheet_mismatches_indiv),
    ieee_float_cells = ieee_float_cells,
    discrepancies = all_disc_df
  ),
  file = "data-raw/processed/audit_results.rds"
)
cat("Saved data-raw/processed/audit_results.rds successfully.\n")
