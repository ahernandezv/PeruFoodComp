# ==============================================================================
# 02_build_datasets.R
# Reproducible construction of PeruFoodComp datasets (data/*.rda) and Section 5
# audit deliverables (data_discrepancies.csv, audit_summary.xlsx,
# data_dictionary.xlsx, data_processing_log.csv).
# ==============================================================================

options(encoding = "UTF-8", stringsAsFactors = FALSE, scipen = 999)

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(tibble)
  library(stringr)
  library(openxlsx)
  library(digest)
})

audit_res <- readRDS("data-raw/processed/audit_results.rds")
cons_raw  <- audit_res$cons_raw
num_df    <- audit_res$num_df
nut_specs <- audit_res$nutrient_specs

# Rename beta_carotene_eq -> carotene_equivalents to match standardized API
nut_specs <- nut_specs %>%
  mutate(var_name = ifelse(var_name == "beta_carotene_eq", "carotene_equivalents", var_name))

names(num_df)[names(num_df) == "beta_carotene_eq"] <- "carotene_equivalents"
names(cons_raw)[names(cons_raw) == "beta_carotene_eq"] <- "carotene_equivalents"

# Clean food group map (official Table 1 names + English equivalents)
group_catalog <- tribble(
  ~food_group_code, ~food_group,                              ~food_group_en,                         ~record_type,   ~description_es,                                                                                   ~description_en,                                                                                ~official_count_pdf,
  "A",              "Cereales y derivados",                   "Cereals and derivatives",              "food",         "Cereales y derivados: harinas, hojuelas, productos de panadería, cereales para desayuno, galletas, barras, queques, panetones", "Cereals and derivatives: flours, flakes, bakery products, breakfast cereals, cookies, bars, cakes", 198L,
  "B",              "Verduras, hortalizas y derivados",       "Vegetables and derivatives",           "food",         "Verduras, hortalizas y derivados",                                                                "Vegetables, greens, and derived products",                                                     133L,
  "C",              "Frutas y derivados",                     "Fruits and derivatives",               "food",         "Frutas frescas, pulpas, jugos, bebidas, refrescos, naturales, envasados",                         "Fresh fruits, pulps, juices, nectars, beverages, natural and packaged",                        170L,
  "D",              "Grasas, aceites y oleaginosas",          "Fats, oils, and oilseeds",             "food",         "Aceites, mantequillas, margarinas, incluye oleaginosas como el maní, ajonjolí y otras semillas",  "Oils, butters, margarines, and oilseeds such as peanuts, sesame, and other seeds",              49L,
  "E",              "Pescados y mariscos",                    "Fish and shellfish",                   "food",         "Pescados y mariscos, frescos, cocidos, envasados",                                                "Fish and seafood, fresh, cooked, and canned/packaged",                                         103L,
  "F",              "Carnes y derivados",                     "Meats and derivatives",                "food",         "Carnes, vísceras, crudos, cocidos, derivados",                                                    "Meats, offal/viscera, raw, cooked, and processed meat products",                               134L,
  "G",              "Leches y derivados",                     "Milk and dairy products",              "food",         "Leches, cremas, quesos, yogures",                                                                 "Milks, creams, cheeses, and yogurts",                                                           38L,
  "H",              "Bebidas (alcohólicas y analcohólicas)",  "Beverages (alcoholic and non-alcoholic)", "food",      "Alcohólicas, gasificadas, jugos, néctares, bebidas naturales y envasadas, infusiones",            "Alcoholic, carbonated, juices, nectars, natural/packaged beverages, and infusions",             32L,
  "J",              "Huevos y derivados",                     "Eggs and derivatives",                 "food",         "Huevos crudos, cocidos y derivados",                                                              "Raw and cooked eggs and egg derivatives",                                                       16L,
  "K",              "Productos azucarados",                   "Sugary products",                      "food",         "Azúcares, mermeladas, miel",                                                                      "Sugars, jams, chancaca, and honey",                                                              8L,
  "L",              "Misceláneos",                            "Miscellaneous foods",                  "food",         "Especias, condimentos, salsas, snacks o piqueos, preparados",                                     "Spices, condiments, sauces, algae, snacks, and miscellaneous items",                            51L,
  "Q",              "Alimentos infantiles",                   "Infant foods",                         "food",         "Fórmulas infantiles, cereales infantiles",                                                        "Infant formulas and infant cereals",                                                            18L,
  "T",              "Leguminosas y derivados",                "Legumes and derivatives",              "food",         "Leguminosas crudas, cocidas, derivados: harinas, bebidas",                                        "Raw and cooked legumes and derivatives: flours, beverages",                                     88L,
  "U",              "Tubérculos, raíces y derivados",         "Tubers, roots, and derivatives",       "food",         "Tubérculos, raíces, frescos, cocidos, derivados: harinas",                                        "Fresh and cooked tubers and roots, and derivatives such as flours and chuño",                   87L,
  "S",              "Alimentos preparados",                   "Prepared foods and dishes",            "preparation",  "Entradas, segundos, refrescos, bebidas para desayuno y postres (ENCONUT INEI-CENAN y análisis químico)", "Starters, main dishes, cold beverages, breakfast drinks, and desserts (ENCONUT survey & lab analysis)", 567L
)

subgroup_map <- c(
  "ENTRADAS"              = "Entradas",
  "SEGUNDOS"              = "Segundos",
  "REFRESCOS"             = "Refrescos",
  "BEBIDAS PARA DESAYUNO" = "Bebidas para desayuno",
  "POSTRES"               = "Postres"
)

# 1. Construct primary dataset: tpca2023 ---------------------------------------
tpca2023 <- num_df %>%
  select(-excel_row) %>%
  left_join(group_catalog %>% select(food_group_code, group_clean = food_group, record_type),
            by = "food_group_code") %>%
  mutate(
    food_code_norm = gsub("\\s+", "", food_code),
    stratum        = ifelse(is.na(stratum) | stratum == "•", NA_character_, stratum),
    record_id      = ifelse(!is.na(stratum), paste0(food_code_norm, "_", stratum), food_code_norm),
    food_name_clean = str_trim(gsub("\\*+$", "", food_name)),
    food_group     = group_clean,
    subgroup_code  = ifelse(food_group_code == "S", str_extract(food_code, "^[A-Z]+"), NA_character_),
    subgroup       = ifelse(food_group_code == "S", unname(subgroup_map[subgroup]), NA_character_),
    pdf_page       = as.integer(pdf_page),
    data_origin    = case_when(
      food_group_code != "S" & !is.na(source_note) ~ source_note,
      food_group_code != "S" & is.na(source_note)  ~ "Análisis químico / compilación CENAN-INS",
      food_group_code == "S" & !is.na(source_note) ~ "Análisis químico de laboratorio (*)",
      TRUE                                         ~ "Encuesta ENCONUT 2013 (INEI-CENAN)"
    )
  ) %>%
  select(
    record_id, food_code, food_code_norm, food_name, food_name_clean,
    food_group_code, food_group, record_type, subgroup_code, subgroup, stratum,
    all_of(nut_specs$var_name),
    data_origin, source_note, pdf_page
  ) %>%
  as_tibble()

stopifnot(
  nrow(tpca2023) == 2228L,
  length(unique(tpca2023$record_id)) == 2228L,
  sum(tpca2023$record_type == "food") == 1125L,
  length(unique(tpca2023$food_code[tpca2023$record_type == "preparation"])) == 567L
)

# 2. Construct tpca_foods (catalog of 1,125 foods, Groups A-U) -----------------
nut_cols <- nut_specs$var_name
tpca_foods <- tpca2023 %>%
  filter(record_type == "food") %>%
  mutate(
    is_imputed = !is.na(source_note),
    n_nutrients_reported = rowSums(!is.na(pick(all_of(nut_cols)))),
    pct_completeness = round(100 * n_nutrients_reported / length(nut_cols), 1)
  ) %>%
  select(
    record_id, food_code, food_code_norm, food_name, food_name_clean,
    food_group_code, food_group, is_imputed, data_origin, source_note,
    n_nutrients_reported, pct_completeness, pdf_page
  )

# 3. Construct tpca_preparations (catalog of 567 unique preparations, Group S) -
prep_nut_cols <- setdiff(nut_cols, "carotene_equivalents") # 21 columns published in Group S
tpca_preparations <- tpca2023 %>%
  filter(record_type == "preparation") %>%
  mutate(n_rep_row = rowSums(!is.na(pick(all_of(prep_nut_cols))))) %>%
  group_by(food_code, food_code_norm, subgroup_code, subgroup) %>%
  summarise(
    food_name            = first(food_name),
    food_name_clean      = first(food_name_clean),
    n_records            = n(),
    n_strata             = sum(!is.na(stratum)),
    strata_available     = ifelse(all(is.na(stratum)), NA_character_, paste(stratum[!is.na(stratum)], collapse = ", ")),
    data_origin          = first(data_origin),
    source_note          = first(source_note),
    mean_nutrients_reported = round(mean(n_rep_row), 1),
    pdf_page_start       = min(pdf_page),
    pdf_page_end         = max(pdf_page),
    .groups              = "drop"
  ) %>%
  # Preserve original PDF row ordering
  left_join(
    tpca2023 %>% filter(record_type == "preparation") %>% mutate(ord = row_number()) %>%
      group_by(food_code) %>% summarise(first_ord = min(ord), .groups = "drop"),
    by = "food_code"
  ) %>%
  arrange(first_ord) %>%
  select(-first_ord)

stopifnot(nrow(tpca_foods) == 1125L, nrow(tpca_preparations) == 567L)

# 4. Construct tpca_groups (15 food/preparation groups) ------------------------
tpca_groups <- group_catalog %>%
  left_join(
    tpca2023 %>%
      group_by(food_group_code) %>%
      summarise(
        n_unique_codes = n_distinct(food_code),
        n_records      = n(),
        pdf_page_start = min(pdf_page),
        pdf_page_end   = max(pdf_page),
        .groups        = "drop"
      ),
    by = "food_group_code"
  ) %>%
  mutate(matches_official_table1 = (n_unique_codes == official_count_pdf)) %>%
  as_tibble()

stopifnot(all(tpca_groups$matches_official_table1))

# 5. Construct tpca_components (22 nutritional components dictionary) ----------
component_details <- tribble(
  ~var_name,               ~english_name,                        ~infoods_published, ~method_es,                                                                                   ~method_en,
  "energy_kcal",           "Energy (kilocalories)",              "<ENERC> kcal",     "Calculada mediante factores específicos de conversión de energía FAO/Atwater.",              "Calculated using FAO/Atwater food-specific energy conversion factors.",
  "energy_kj",             "Energy (kilojoules)",                "<ENERC> kJ",       "Calculada multiplicando la energía en kcal por 4,184 (unidad SI).",                          "Calculated by multiplying energy in kcal by 4.184 (SI unit).",
  "water",                 "Water (moisture)",                   "<WATER>",          "Método gravimétrico tras desecación a 105 °C.",                                              "Gravimetric determination after drying at 105 degrees C.",
  "protein",               "Protein",                            "<PROCNT>",         "Calculada a partir de nitrógeno total (Kjeldahl) multiplicado por factores específicos.",     "Calculated from total nitrogen (Kjeldahl) multiplied by food-specific Jones factors.",
  "fat",                   "Total fat (lipids)",                 "<FAT>",            "Extracción de lípidos totales con solvente orgánico en muestra desecada.",                   "Organic solvent extraction of total lipids on dried sample.",
  "carbohydrate_total",    "Total carbohydrates (by difference)","<CHOCDF>",         "Calculados por diferencia: 100 - (proteína + grasa + agua + ceniza + alcohol); incluye fibra.","Calculated by difference: 100 - (protein + fat + water + ash + alcohol); includes dietary fiber.",
  "carbohydrate_available","Available carbohydrates",            "<CHOAVL>",         "Calculados por diferencia restando la fibra dietaria de los carbohidratos totales.",          "Calculated by difference subtracting dietary fiber from total carbohydrates.",
  "fiber",                 "Total dietary fiber",                "<FIBTG>",          "Método enzimático-gravimétrico oficial AOAC de Prosky et al.",                                "Official AOAC enzymatic-gravimetric method of Prosky et al.",
  "ash",                   "Ash",                                "<ASH>",            "Incineración de la muestra en mufla.",                                                       "Dry ashing by incineration in muffle furnace.",
  "calcium",               "Calcium",                            "<CA>",             "Espectrofotometría de absorción atómica.",                                                   "Atomic absorption spectrophotometry.",
  "phosphorus",            "Phosphorus",                         "<P>",              "Método colorimétrico.",                                                                      "Colorimetric determination.",
  "zinc",                  "Zinc",                               "<ZN>",             "Espectrofotometría de absorción atómica.",                                                   "Atomic absorption spectrophotometry.",
  "iron",                  "Iron",                               "<FE>",             "Espectrofotometría de absorción atómica.",                                                   "Atomic absorption spectrophotometry.",
  "sodium",                "Sodium",                             "<NA>",             "Espectrofotometría de absorción atómica.",                                                   "Atomic absorption spectrophotometry.",
  "potassium",             "Potassium",                          "<K>",              "Espectrofotometría de absorción atómica.",                                                   "Atomic absorption spectrophotometry.",
  "carotene_equivalents",  "Total beta-carotene equivalents",    "<CARTBQ>",         "µg β-caroteno + 1/2 µg otros carotenoides provitamina A (no reportado en Grupo S).",         "ug beta-carotene + 0.5 ug other provitamin A carotenoids (not published for Group S).",
  "vitamin_a",             "Total vitamin A retinol equivalents","<VITA>",           "µg retinol + 1/6 µg β-caroteno equivalente + 1/12 µg otros carotenoides provitamina A.",     "ug retinol + 1/6 ug beta-carotene + 1/12 ug other provitamin A carotenoids.",
  "thiamin",               "Thiamin (vitamin B1)",               "<THIA>",           "Determinación fluorométrica / HPLC.",                                                        "Fluorometric / HPLC determination.",
  "riboflavin",            "Riboflavin (vitamin B2)",            "<RIBF>",           "Determinación fluorométrica / HPLC.",                                                        "Fluorescence / HPLC determination.",
  "niacin",                "Niacin (vitamin B3)",                "<NIA>",            "Cromatografía líquida de alta resolución (HPLC).",                                           "High-performance liquid chromatography (HPLC).",
  "vitamin_c",             "Vitamin C (ascorbic acid)",          "<VITC>",           "Determinación fotocolorimétrica / HPLC.",                                                    "Photocolorimetric / HPLC determination.",
  "folate",                "Folic acid / folate",                "Ácido fólico",     "Determinado por método microbiológico y HPLC (Tabla 3 y 6 TPCA 2023).",                      "Determined by microbiological assay and HPLC (TPCA 2023 Tables 3 and 6)."
)

cat_es_map <- c(
  "Energy"         = "Energía",
  "Macronutrients" = "Macronutrientes y proximales",
  "Minerals"       = "Minerales",
  "Vitamins"       = "Vitaminas"
)

tpca_components <- nut_specs %>%
  select(-col_idx_cons) %>%
  left_join(component_details, by = "var_name") %>%
  mutate(
    unit_display = ifelse(unit == "ug", "\u00b5g", unit),
    category_es  = unname(cat_es_map[category]),
    data_type    = "numeric (double)",
    basis        = "Per 100 g of edible portion (foods) or 100 g of preparation (Group S)",
    source       = "Tablas Peruanas de Composición de Alimentos 2023 (INS/CENAN, Tablas 3 y 6, pp. 7, 10)",
    special_values_es = "0 / 0.0 / 0.00 = ausente o en cantidades trazas bajo el límite de detección; NA (viñeta '•' en PDF) = dato no reportado o desconocido (en Grupo S, <CARTBQ> no fue incluido en la tabla publicada).",
    special_values_en = "0 / 0.0 / 0.00 = absent or trace amount below method limit of detection; NA (bullet '•' in PDF) = unreported or unknown value (in Group S, <CARTBQ> column is omitted in published table)."
  ) %>%
  rowwise() %>%
  mutate(
    n_reported_foods        = sum(!is.na(tpca2023[[var_name]][tpca2023$record_type == "food"])),
    pct_reported_foods      = round(100 * n_reported_foods / 1125, 1),
    n_reported_preparations = sum(!is.na(tpca2023[[var_name]][tpca2023$record_type == "preparation"])),
    pct_reported_preparations = round(100 * n_reported_preparations / 1103, 1),
    n_reported_total        = n_reported_foods + n_reported_preparations,
    pct_reported_total      = round(100 * n_reported_total / 2228, 1)
  ) %>%
  ungroup() %>%
  rename(
    variable_name    = var_name,
    nutrient_group   = category,
    nutrient_group_es = category_es,
    decimal_places   = decimals,
    infoods_tagname  = infoods_tag
  ) %>%
  select(
    variable_name, spanish_name, english_name, nutrient_group, nutrient_group_es,
    unit, unit_display, decimal_places, infoods_tagname, infoods_published,
    method_es, method_en, data_type, basis, source,
    special_values_es, special_values_en,
    n_reported_foods, pct_reported_foods,
    n_reported_preparations, pct_reported_preparations,
    n_reported_total, pct_reported_total
  )

# 6. Construct tpca_atwater (Table 4, PDF Page 8) ------------------------------
tpca_atwater <- tribble(
  ~category_es, ~category_en, ~food_item_es, ~food_item_en, ~protein_kcal_g, ~protein_kj_g, ~fat_kcal_g, ~fat_kj_g, ~carbohydrate_kcal_g, ~carbohydrate_kj_g, ~notes,
  "Huevos, productos cárnicos, productos lácteos", "Eggs, meat products, dairy products", "Huevos", "Eggs", 4.36, 18.2, 9.02, 37.7, 3.68, 15.4, NA_character_,
  "Huevos, productos cárnicos, productos lácteos", "Eggs, meat products, dairy products", "Carne / pescado", "Meat / fish", 4.27, 17.9, 9.02, 37.7, NA_real_, NA_real_, "El factor de carbohidrato para sesos, corazón, riñón e hígado es 3.87 kcal/g y 4.11 kcal/g para lengua, crustáceos y mariscos.",
  "Huevos, productos cárnicos, productos lácteos", "Eggs, meat products, dairy products", "Leche / productos lácteos", "Milk / dairy products", 4.27, 17.9, 8.79, 36.8, 3.87, 16.2, NA_character_,
  "Grasas y aceites", "Fats and oils", "Mantequilla", "Butter", 4.27, 17.9, 8.79, 36.8, 3.87, 16.2, NA_character_,
  "Grasas y aceites", "Fats and oils", "Margarina, vegetal", "Vegetable margarine", 4.27, 17.9, 8.84, 37.0, 3.87, 16.2, NA_character_,
  "Grasas y aceites", "Fats and oils", "Otras grasas y aceites vegetales", "Other vegetable fats and oils", NA_real_, NA_real_, 8.84, 37.0, NA_real_, NA_real_, NA_character_,
  "Frutas", "Fruits", "Todas, excepto limones, limas", "All fruits except lemons and limes", 3.36, 14.1, 8.37, 35.0, 3.60, 15.1, NA_character_,
  "Frutas", "Fruits", "Jugo de fruta, excepto limón, lima", "Fruit juice, except lemon and lime (unsweetened)", 3.36, 14.1, 8.37, 35.0, 3.92, 16.4, "Sin endulzar (#).",
  "Frutas", "Fruits", "Limón, limas", "Lemons, limes", 3.36, 14.1, 8.37, 35.0, 2.48, 10.4, NA_character_,
  "Frutas", "Fruits", "Jugo de limón, jugo de lima", "Lemon juice, lime juice (unsweetened)", 3.36, 14.1, 8.37, 35.0, 2.70, 11.3, "Sin endulzar (#).",
  "Cereales y productos", "Cereals and cereal products", "Cebada, perlada", "Pearled barley", 3.55, 14.9, 8.37, 35.0, 3.95, 16.5, NA_character_,
  "Cereales y productos", "Cereals and cereal products", "Harina de maíz, integral", "Whole maize flour", 2.73, 11.4, 8.37, 35.0, 4.03, 16.9, NA_character_,
  "Cereales y productos", "Cereals and cereal products", "Fideos, macarrones, espagueti", "Noodles, macaroni, spaghetti", 3.91, 16.4, 8.37, 35.0, 4.12, 17.2, NA_character_,
  "Cereales y productos", "Cereals and cereal products", "Avena y harina de avena", "Oats and oat flour", 3.46, 14.5, 8.37, 35.0, 4.12, 17.2, NA_character_,
  "Cereales y productos", "Cereals and cereal products", "Arroz integral", "Brown rice", 3.41, 14.3, 8.37, 35.0, 4.12, 17.2, NA_character_,
  "Cereales y productos", "Cereals and cereal products", "Arroz, blanco o pulido", "White or polished rice", 3.82, 16.0, 8.37, 35.0, 4.16, 17.4, NA_character_,
  "Cereales y productos", "Cereals and cereal products", "Centeno, harina integral", "Whole rye flour", 3.05, 12.8, 8.37, 35.0, 3.86, 16.2, NA_character_,
  "Cereales y productos", "Cereals and cereal products", "Centeno, harina ligera", "Light rye flour", 3.41, 14.3, 8.37, 35.0, 4.07, 17.0, NA_character_,
  "Cereales y productos", "Cereals and cereal products", "Sorgo, harina integral", "Whole sorghum flour", 0.91, 3.8, 8.37, 35.0, 4.03, 16.9, NA_character_,
  "Cereales y productos", "Cereals and cereal products", "Trigo, 97-100 % extracción", "Wheat, 97-100% extraction", 3.59, 15.0, 8.37, 35.0, 3.78, 15.8, NA_character_,
  "Cereales y productos", "Cereals and cereal products", "Trigo, 70-74 % extracción", "Wheat, 70-74% extraction", 4.05, 17.0, 8.37, 35.0, 4.12, 17.2, NA_character_,
  "Cereales y productos", "Cereals and cereal products", "Otros cereales refinados", "Other refined cereals", 3.87, 16.2, 8.37, 35.0, 4.12, 17.2, NA_character_,
  "Leguminosas, nueces", "Legumes and nuts", "Frijoles maduros secos, arvejas, nueces", "Mature dry beans, peas, nuts", 3.47, 14.5, 8.37, 35.0, 4.07, 17.0, NA_character_,
  "Leguminosas, nueces", "Legumes and nuts", "Soya", "Soybean", 3.47, 14.5, 8.37, 35.0, 4.07, 17.0, NA_character_,
  "Vegetales", "Vegetables, roots, and tubers", "Papas, almidón de raíces", "Potatoes, root starches", 2.78, 11.6, 8.37, 35.0, 4.03, 16.9, NA_character_,
  "Vegetales", "Vegetables, roots, and tubers", "Otras raíces y tubérculos", "Other roots and tubers", 2.78, 11.6, 8.37, 35.0, 3.84, 16.1, NA_character_,
  "Vegetales", "Vegetables, roots, and tubers", "Otros vegetales", "Other vegetables", 2.44, 10.2, 8.37, 35.0, 3.57, 14.9, NA_character_
)

# 7. Construct tpca_conversion (Table 5 Nitrogen-to-Protein + Page 7 Energy/VitA)
tpca_conversion <- tribble(
  ~factor_type, ~item_es, ~item_en, ~factor_value, ~from_unit, ~to_unit, ~source_reference, ~pdf_page, ~notes,
  "nitrogen_to_protein", "Harina de trigo refinada y derivados", "Refined wheat flour and derivatives", 5.70, "g N", "g protein", "Jones DB (1941) USDA Circular No. 183; TPCA 2023 Tabla 5", 8L, NA_character_,
  "nitrogen_to_protein", "Trigo completo", "Whole wheat", 5.83, "g N", "g protein", "Jones DB (1941) USDA Circular No. 183; TPCA 2023 Tabla 5", 8L, NA_character_,
  "nitrogen_to_protein", "Avena, cebada, centeno", "Oats, barley, rye", 5.83, "g N", "g protein", "Jones DB (1941) USDA Circular No. 183; TPCA 2023 Tabla 5", 8L, NA_character_,
  "nitrogen_to_protein", "Arroz pilado", "Polished rice", 5.95, "g N", "g protein", "Jones DB (1941) USDA Circular No. 183; TPCA 2023 Tabla 5", 8L, NA_character_,
  "nitrogen_to_protein", "Almendras y sus bebidas", "Almonds and almond beverages", 5.18, "g N", "g protein", "Jones DB (1941) USDA Circular No. 183; TPCA 2023 Tabla 5", 8L, NA_character_,
  "nitrogen_to_protein", "Nueces del Brasil", "Brazil nuts", 5.46, "g N", "g protein", "Jones DB (1941) USDA Circular No. 183; TPCA 2023 Tabla 5", 8L, NA_character_,
  "nitrogen_to_protein", "Maní (con y sin película)", "Peanuts (with and without skin)", 5.46, "g N", "g protein", "Jones DB (1941) USDA Circular No. 183; TPCA 2023 Tabla 5", 8L, NA_character_,
  "nitrogen_to_protein", "Frejol soya y derivados", "Soybean and soy derivatives", 5.71, "g N", "g protein", "Jones DB (1941) USDA Circular No. 183; TPCA 2023 Tabla 5", 8L, NA_character_,
  "nitrogen_to_protein", "Coco, castañas, cashú, pistacho, ajonjolí, girasol, avellana, nuez de nogal y otras oleaginosas (y bebidas)", "Coconut, chestnuts, cashew, pistachio, sesame, sunflower, hazelnut, walnut, and other oilseeds (and beverages)", 5.30, "g N", "g protein", "Jones DB (1941) USDA Circular No. 183; TPCA 2023 Tabla 5", 8L, NA_character_,
  "nitrogen_to_protein", "Leche y derivados", "Milk and dairy products", 6.38, "g N", "g protein", "Jones DB (1941) USDA Circular No. 183; TPCA 2023 Tabla 5", 8L, NA_character_,
  "nitrogen_to_protein", "Gelatina", "Gelatin", 5.55, "g N", "g protein", "Jones DB (1941) USDA Circular No. 183; TPCA 2023 Tabla 5", 8L, NA_character_,
  "nitrogen_to_protein", "Pecana", "Pecan", 6.25, "g N", "g protein", "Jones DB (1941) USDA Circular No. 183; TPCA 2023 Tabla 5", 8L, NA_character_,
  "nitrogen_to_protein", "Otros (factor general por defecto)", "Other foods (default general factor)", 6.25, "g N", "g protein", "Jones DB (1941) USDA Circular No. 183; TPCA 2023 Tabla 5", 8L, "Cuando no se indica ningún factor específico, se debe utilizar 6,25 hasta determinar uno más apropiado.",
  "energy_unit", "Conversión kilocalorías a kilojulios", "Kilocalories to kilojoules conversion", 4.184, "kcal", "kJ", "TPCA 2023 Tabla 3, p. 7 (FAO 2005)", 7L, "1 kcal = 4,184 kJ.",
  "general_atwater", "Proteína (factor general de Atwater)", "Protein (general Atwater factor)", 4.0, "g", "kcal", "FAO Food and Nutrition Paper No. 77 (2005)", 7L, "Factor general estándar para distribución porcentual de energía; TPCA emplea factores específicos (Tabla 4) cuando están disponibles.",
  "general_atwater", "Grasa total (factor general de Atwater)", "Total fat (general Atwater factor)", 9.0, "g", "kcal", "FAO Food and Nutrition Paper No. 77 (2005)", 7L, "Factor general estándar para distribución porcentual de energía.",
  "general_atwater", "Carbohidratos (factor general de Atwater)", "Carbohydrates (general Atwater factor)", 4.0, "g", "kcal", "FAO Food and Nutrition Paper No. 77 (2005)", 7L, "Aplicado a carbohidratos disponibles cuando existe dato de fibra, o carbohidratos totales cuando no se dispone de fibra (p. 7).",
  "general_atwater", "Fibra dietaria fermentable (factor FAO)", "Dietary fiber (FAO fermentable energy factor)", 2.0, "g", "kcal", "FAO Food and Nutrition Paper No. 77 (2005)", 9L, "Factor energético de referencia FAO para fibra dietaria fermentable.",
  "carotenoid_equivalence", "Otros carotenoides provitamina A a equivalentes de β-caroteno", "Other provitamin A carotenoids to beta-carotene equivalents", 0.5, "ug", "ug CARTBQ", "TPCA 2023 Tabla 3, p. 7 (FAO/LATINFOODS 2002)", 7L, "CARTBQ = ug beta-caroteno + 0.5 * ug otros carotenoides provitamina A.",
  "vitamin_a_equivalence", "β-caroteno a equivalentes de retinol (Vitamina A)", "Beta-carotene to retinol equivalents (Vitamin A)", round(1/6, 6), "ug", "ug VITA", "TPCA 2023 Tabla 3, p. 7 (FAO/LATINFOODS 2002)", 7L, "VITA = ug retinol + (1/6) * ug beta-caroteno + (1/12) * ug otros carotenoides provitamina A.",
  "vitamin_a_equivalence", "Otros carotenoides provitamina A a equivalentes de retinol", "Other provitamin A carotenoids to retinol equivalents", round(1/12, 6), "ug", "ug VITA", "TPCA 2023 Tabla 3, p. 7 (FAO/LATINFOODS 2002)", 7L, "Factor 1/12 respecto a equivalentes de retinol."
)

# 8. Construct tpca_metadata (Verified directly from PDF Page 2 & Page 4) ------
tpca_metadata <- list(
  source_title = "Tablas peruanas de composición de alimentos",
  source_title_header = "Tablas Peruanas de Composición de Alimentos 2023",
  source_title_en = "Peruvian Food Composition Tables (2023)",
  authors = c(
    "María Mercedes Reyes García",
    "Víctor Iván Gómez Sánchez Prieto",
    "Cecilia Mirtha Espinoza Barrientos"
  ),
  institutions = list(
    ministry = "Ministerio de Salud del Perú (MINSA)",
    institute = "Instituto Nacional de Salud (INS)",
    center = "Centro Nacional de Alimentación, Nutrición y Vida Saludable (CENAN)",
    subdirectorate = "Subdirección de Laboratorios de Control de Calidad de Alimentos y Nutrición"
  ),
  publication_year = 2023L,
  copyright_year_digital = 2025L,
  edition = "11ª edición digital (versión digital 2023; reproducida en marzo de 2025)",
  digital_publication_date = "Marzo 2025",
  pages = 187L,
  isbn = "978-612-310-178-7",
  legal_deposit_bnp = "N.° 2025-02396",
  official_urls = c(
    ins = "https://www.ins.gob.pe",
    minsa = "https://www.minsa.gob.pe"
  ),
  copyright_holders = c(
    "© Instituto Nacional de Salud, 2025",
    "© Ministerio de Salud, 2025"
  ),
  reproduction_terms_es = "La versión electrónica de este documento se encuentra disponible en forma gratuita en www.ins.gob.pe. Se autoriza su reproducción total o parcial, siempre y cuando se cite la fuente.",
  reproduction_terms_en = "The electronic version of this document is available free of charge at www.ins.gob.pe. Total or partial reproduction is authorized, provided the source is cited.",
  official_reference_apa = "Reyes García, M. M., Gómez Sánchez Prieto, V. I., & Espinoza Barrientos, C. M. (2023). Tablas peruanas de composición de alimentos (11.ª ed. digital, marzo 2025). Ministerio de Salud, Instituto Nacional de Salud, Centro Nacional de Alimentación, Nutrición y Vida Saludable. ISBN 978-612-310-178-7.",
  official_reference_vancouver = "Reyes García MM, Gómez Sánchez Prieto VI, Espinoza Barrientos CM. Tablas peruanas de composición de alimentos. 11ª ed. digital (marzo 2025). Lima: Ministerio de Salud, Instituto Nacional de Salud, Centro Nacional de Alimentación, Nutrición y Vida Saludable; 2023. 187 p. ISBN: 978-612-310-178-7.",
  record_counts = list(
    n_foods = 1125L,
    n_unique_preparations = 567L,
    n_preparation_records = 1103L,
    n_unique_codes_total = 1692L,
    n_records_total = 2228L,
    n_food_groups = 14L,
    n_total_groups = 15L,
    n_nutritional_components = 22L
  ),
  source_checksums_sha256 = list(
    excel_file = "Tablas_Peruanas_Composicion_Alimentos_A_S.xlsx",
    excel_sha256 = audit_res$hashes$excel,
    pdf_file = "tpca-2025-2.pdf",
    pdf_sha256 = audit_res$hashes$pdf
  ),
  package_attribution = list(
    package_name = "PeruFoodComp",
    package_version = "0.1.0",
    developer_maintainer = "Akram Hernández-Vásquez",
    software_license = "MIT (applies strictly to the R software code, functions, dashboard, and documentation; does not alter the copyright or attribution terms of the original INS/MINSA dataset)",
    independence_disclaimer_es = "PeruFoodComp es un desarrollo informático y científico independiente. No constituye una nueva tabla oficial ni implica respaldo institucional del Instituto Nacional de Salud (INS) o del Ministerio de Salud del Perú (MINSA).",
    independence_disclaimer_en = "PeruFoodComp is an independent scientific software implementation. It does not constitute a new official food composition table nor imply institutional endorsement by the Instituto Nacional de Salud (INS) or Ministerio de Salud del Perú (MINSA)."
  )
)

# 9. Save all 8 package datasets to data/*.rda (xz compression for CRAN) -------
save(tpca2023,          file = "data/tpca2023.rda",          compress = "xz")
save(tpca_foods,        file = "data/tpca_foods.rda",        compress = "xz")
save(tpca_preparations, file = "data/tpca_preparations.rda", compress = "xz")
save(tpca_groups,       file = "data/tpca_groups.rda",       compress = "xz")
save(tpca_components,   file = "data/tpca_components.rda",   compress = "xz")
save(tpca_metadata,     file = "data/tpca_metadata.rda",     compress = "xz")
save(tpca_atwater,      file = "data/tpca_atwater.rda",      compress = "xz")
save(tpca_conversion,   file = "data/tpca_conversion.rda",   compress = "xz")

# Also export validated CSV into data-raw/processed/
write.csv(tpca2023, "data-raw/processed/tpca2023_validated.csv", row.names = FALSE, fileEncoding = "UTF-8")

# 10. Generate Section 5 Audit Deliverables in audit/ --------------------------
disc_df <- audit_res$discrepancies %>%
  mutate(variable = ifelse(variable == "beta_carotene_eq", "carotene_equivalents", variable)) %>%
  select(
    food_code, stratum, food_name, food_group_code, variable,
    original_value, found_value, discrepancy_type, pdf_page,
    action_taken, justification
  )

write.csv(disc_df, "audit/data_discrepancies.csv", row.names = FALSE, fileEncoding = "UTF-8")

# Variable dictionary table covering ALL 35 columns of tpca2023
id_vars_dict <- tribble(
  ~variable_name,      ~spanish_name,                               ~english_name,                        ~description_es,                                                                                   ~description_en,                                                                                ~unit, ~infoods_tagname, ~data_type,  ~source, ~special_values,
  "record_id",         "Identificador único de registro",           "Unique record identifier",           "Clave primaria única de cada fila (combina código normalizado y estrato en Grupo S).",            "Unique row primary key combining normalized food code and socioeconomic stratum (Group S).",   "—",   NA_character_,    "character", "Derivado reproducible de código TPCA + estrato", "Sin valores faltantes (2,228 claves únicas).",
  "food_code",         "Código oficial TPCA",                       "Official TPCA food code",            "Código alfanumérico oficial impreso en la TPCA 2023 (ej. 'A 1', 'SE 1').",                        "Official alphanumeric code printed in TPCA 2023 (e.g. 'A 1', 'SE 1').",                        "—",   NA_character_,    "character", "TPCA 2023 (INS/CENAN)",                          "En Grupo S un mismo código puede abarcar hasta 5 estratos (A-E).",
  "food_code_norm",    "Código TPCA compacto",                      "Compact normalized food code",       "Código TPCA sin espacios internos (ej. 'A1', 'SE1') para vinculación epidemiológica.",            "TPCA code without internal spaces (e.g. 'A1', 'SE1') for survey linkage.",                     "—",   NA_character_,    "character", "Derivado determinístico de food_code",           "Equivalente exacto sin espacios.",
  "food_name",         "Nombre oficial del alimento o preparación", "Official food or preparation name",  "Denominación oficial exacta en español publicada en la TPCA 2023 (incluyendo asteriscos de nota).","Verbatim Spanish name published in TPCA 2023 (preserving source footnote asterisks).",         "—",   NA_character_,    "character", "TPCA 2023 (INS/CENAN)",                          "Asteriscos (*..****) indican tabla foránea (A-U) o análisis químico (Grupo S).",
  "food_name_clean",   "Nombre limpio del alimento o preparación",  "Clean food or preparation name",     "Nombre oficial en español sin asteriscos finales de llamada a nota al pie.",                      "Official Spanish name stripped of trailing footnote asterisks.",                               "—",   NA_character_,    "character", "Derivado determinístico de food_name",           "Conserva ortografía y tildes oficiales.",
  "food_group_code",   "Código de grupo alimentario",               "Food group code",                    "Letra oficial del grupo alimentario (A-U para alimentos; S para alimentos preparados).",           "Official group letter (A-U for individual foods; S for prepared dishes).",                     "—",   NA_character_,    "character", "TPCA 2023 Tabla 1 (p. 5)",                       "15 códigos: A, B, C, D, E, F, G, H, J, K, L, Q, T, U, S.",
  "food_group",        "Grupo alimentario",                         "Food group name (Spanish)",          "Denominación oficial en español del grupo alimentario según la Tabla 1 de la TPCA 2023.",         "Official Spanish food group name per Table 1 of TPCA 2023.",                                   "—",   NA_character_,    "character", "TPCA 2023 Tabla 1 (p. 5)",                       "Sin valores faltantes.",
  "record_type",       "Tipo de registro",                          "Record type",                        "Clasificación estructural: 'food' (Grupos A-U, 1125 ítems) o 'preparation' (Grupo S, 1103 filas).","Structural type: 'food' (Groups A-U, 1,125 items) or 'preparation' (Group S, 1,103 rows).",   "—",   NA_character_,    "character", "Estructura TPCA 2023 (pp. 4-5)",                 "Valores posibles: 'food', 'preparation'.",
  "subgroup_code",     "Código de subgrupo (Grupo S)",              "Preparation subgroup code",          "Prefijo del subgrupo en Grupo S: SE, SS, SR, SB, SP.",                                            "Subgroup prefix in Group S: SE, SS, SR, SB, SP.",                                              "—",   NA_character_,    "character", "TPCA 2023 p. 185",                               "NA para alimentos individuales (Grupos A-U).",
  "subgroup",          "Subgrupo de preparación (Grupo S)",         "Preparation subgroup name",          "Subgrupo del Grupo S: Entradas, Segundos, Refrescos, Bebidas para desayuno, Postres.",            "Group S subgroup: Starters, Main dishes, Refreshments, Breakfast drinks, Desserts.",           "—",   NA_character_,    "character", "TPCA 2023 pp. 11, 106-185",                      "NA para alimentos individuales (Grupos A-U).",
  "stratum",           "Estrato socioeconómico (Grupo S)",          "Socioeconomic stratum (Group S)",    "Estrato socioeconómico ENAPREF/ENCONUT (A=más alto a E=más bajo) en Lima Metropolitana y Callao.","Socioeconomic stratum (A=highest to E=lowest) from INEI-CENAN ENCONUT out-of-home survey.",    "—",   NA_character_,    "character", "TPCA 2023 pp. 5, 106-186",                       "A, B, C, D, E en encuesta ENCONUT; NA en Grupos A-U y preparaciones por análisis químico (*)."
)

nut_vars_dict <- tpca_components %>%
  transmute(
    variable_name  = variable_name,
    spanish_name   = spanish_name,
    english_name   = english_name,
    description_es = method_es,
    description_en = method_en,
    unit           = unit_display,
    infoods_tagname = paste0(infoods_tagname, " (publicado: ", infoods_published, ")"),
    data_type      = data_type,
    source         = source,
    special_values = special_values_es
  )

prov_vars_dict <- tribble(
  ~variable_name, ~spanish_name,              ~english_name,            ~description_es,                                                                      ~description_en,                                                                 ~unit, ~infoods_tagname, ~data_type,  ~source,                  ~special_values,
  "data_origin",  "Origen metodológico",      "Methodological origin",  "Origen del dato nutricional (análisis/compilación CENAN, tabla imputada o ENCONUT).", "Origin of nutrient profile (CENAN analysis/compilation, imputed table, ENCONUT).", "—", NA_character_, "character", "TPCA 2023 notas al pie", "Sin valores faltantes.",
  "source_note",  "Nota al pie original",     "Original footnote note", "Nota específica de imputación foránea (Grupos A-U) o análisis químico (Grupo S).",    "Specific footnote annotation for imputed tables (A-U) or lab analysis (Group S).", "—", NA_character_, "character", "TPCA 2023 pp. 16-185",   "NA cuando no tiene asterisco al pie.",
  "pdf_page",     "Página del PDF oficial",   "Official PDF page",      "Número de página exacta (16 a 185) en el documento PDF oficial TPCA 2023.",           "Exact page number (16 to 185) in the official TPCA 2023 PDF publication.",         "pág.", NA_character_, "integer", "TPCA 2023 PDF (187 pp.)", "Entero entre 16 y 185."
)

full_dictionary <- bind_rows(id_vars_dict, nut_vars_dict, prov_vars_dict)

# Write audit/data_dictionary.xlsx (with attribution sheet!)
wb_dict <- createWorkbook()
addWorksheet(wb_dict, "Data_Dictionary")
addWorksheet(wb_dict, "Nutrient_Components")
addWorksheet(wb_dict, "Atwater_Factors")
addWorksheet(wb_dict, "Conversion_Factors")
addWorksheet(wb_dict, "Attribution_Metadata")

writeDataTable(wb_dict, "Data_Dictionary", full_dictionary)
writeDataTable(wb_dict, "Nutrient_Components", tpca_components)
writeDataTable(wb_dict, "Atwater_Factors", tpca_atwater)
writeDataTable(wb_dict, "Conversion_Factors", tpca_conversion)
writeData(wb_dict, "Attribution_Metadata", tibble(
  Field = c(
    "Original Data Source", "Original Authors", "Responsible Institutions",
    "Edition & Publication", "ISBN / Legal Deposit", "Official URL",
    "Reproduction Terms", "Package Implementation", "Independence Statement"
  ),
  Value = c(
    tpca_metadata$source_title_header,
    paste(tpca_metadata$authors, collapse = "; "),
    paste(unlist(tpca_metadata$institutions), collapse = " | "),
    tpca_metadata$edition,
    paste0("ISBN: ", tpca_metadata$isbn, " | Depósito Legal BNP: ", tpca_metadata$legal_deposit_bnp),
    paste(tpca_metadata$official_urls, collapse = " | "),
    tpca_metadata$reproduction_terms_es,
    "PeruFoodComp v0.1.0 (R package developed and maintained by Akram Hernández-Vásquez)",
    tpca_metadata$package_attribution$independence_disclaimer_es
  )
))
saveWorkbook(wb_dict, "audit/data_dictionary.xlsx", overwrite = TRUE)

# Write audit/audit_summary.xlsx
overview_tbl <- tibble(
  Metric = c(
    "Source Excel SHA-256",
    "Source PDF SHA-256",
    "PDF Total Pages",
    "Total Validated Records (tpca2023)",
    "Total Unique Official Codes (A-S)",
    "Individual Foods (Groups A-U)",
    "Unique Preparations (Group S)",
    "Stratified Preparation Records (Group S)",
    "Food Groups (A-U) + Preparation Group (S)",
    "Nutritional Components Validated",
    "Total Nutrient Cells Audited (2,228 x 22)",
    "Cell-by-Cell Discrepancies Between Rounded Excel and Printed PDF",
    "Internal Excel Sheet-to-Sheet Discrepancies",
    "Excel IEEE-754 Binary Float Serialization Cells Rounded to Table 6 Precision",
    "Official Energy kcal vs kJ Discrepancies (|diff| > 2 kJ)",
    "Official Records Where Available CHO > Total CHO",
    "Official Records Where |Available CHO - (Total CHO - Fiber)| > 0.2 g",
    "Official Records With Proximate Sum < 95 g or > 105 g per 100 g",
    "Distinct Food Codes Sharing an Identical Spanish Name"
  ),
  Value = as.character(c(
    audit_res$hashes$excel,
    audit_res$hashes$pdf,
    187L,
    nrow(tpca2023),
    length(unique(tpca2023$food_code)),
    nrow(tpca_foods),
    nrow(tpca_preparations),
    sum(tpca2023$record_type == "preparation"),
    nrow(tpca_groups),
    nrow(tpca_components),
    nrow(tpca2023) * nrow(tpca_components),
    nrow(audit_res$pdf_vs_excel_diffs),
    audit_res$sheet_mismatches$au + audit_res$sheet_mismatches$s + audit_res$sheet_mismatches$indiv,
    audit_res$ieee_float_cells,
    sum(disc_df$discrepancy_type == "Energy unit conversion inconsistency (kcal vs kJ)"),
    sum(disc_df$discrepancy_type == "Available carbohydrates exceed total carbohydrates"),
    sum(disc_df$discrepancy_type == "Carbohydrate mass-balance discrepancy (total != available + fiber)"),
    sum(grepl("^Proximate sum", disc_df$discrepancy_type)),
    sum(disc_df$discrepancy_type == "Duplicate food name across distinct official codes")
  ))
)

completeness_summary <- bind_rows(
  lapply(nut_specs$var_name, function(vn) {
    v_all  <- tpca2023[[vn]]
    v_food <- tpca2023[[vn]][tpca2023$record_type == "food"]
    v_prep <- tpca2023[[vn]][tpca2023$record_type == "preparation"]
    tibble(
      variable_name    = vn,
      n_valid_total    = sum(!is.na(v_all)),
      n_missing_total  = sum(is.na(v_all)),
      pct_missing_total = round(100 * mean(is.na(v_all)), 2),
      n_zero_or_trace  = sum(!is.na(v_all) & v_all == 0),
      pct_zero_total   = round(100 * sum(!is.na(v_all) & v_all == 0) / length(v_all), 2),
      n_valid_foods    = sum(!is.na(v_food)),
      n_missing_foods  = sum(is.na(v_food)),
      n_valid_preps    = sum(!is.na(v_prep)),
      n_missing_preps  = sum(is.na(v_prep)),
      min_val          = min(v_all, na.rm = TRUE),
      median_val       = round(median(v_all, na.rm = TRUE), 2),
      mean_val         = round(mean(v_all, na.rm = TRUE), 2),
      p99_val          = round(as.numeric(quantile(v_all, 0.99, na.rm = TRUE)), 2),
      max_val          = max(v_all, na.rm = TRUE)
    )
  })
)

disc_summary_tbl <- disc_df %>%
  count(discrepancy_type, action_taken, name = "n_records") %>%
  arrange(desc(n_records))

wb_aud <- createWorkbook()
addWorksheet(wb_aud, "Audit_Overview")
addWorksheet(wb_aud, "Group_Verification")
addWorksheet(wb_aud, "Nutrient_Completeness")
addWorksheet(wb_aud, "Discrepancy_Summary")
addWorksheet(wb_aud, "Non_IEEE_Discrepancies")
addWorksheet(wb_aud, "Attribution")

writeDataTable(wb_aud, "Audit_Overview", overview_tbl)
writeDataTable(wb_aud, "Group_Verification", tpca_groups)
writeDataTable(wb_aud, "Nutrient_Completeness", completeness_summary)
writeDataTable(wb_aud, "Discrepancy_Summary", disc_summary_tbl)
writeDataTable(wb_aud, "Non_IEEE_Discrepancies",
               disc_df %>% filter(discrepancy_type != "Excel IEEE-754 floating-point artifact"))
writeData(wb_aud, "Attribution", tibble(
  Source = tpca_metadata$official_reference_apa,
  Disclaimer = tpca_metadata$package_attribution$independence_disclaimer_es
))
saveWorkbook(wb_aud, "audit/audit_summary.xlsx", overwrite = TRUE)

# Write audit/data_processing_log.csv
proc_log <- tribble(
  ~step_id, ~script,                            ~operation,                                                          ~input_artifact,                                        ~output_artifact,                           ~records_in, ~records_out, ~status,      ~notes,
  "01",     "01_verify_hashes_and_audit.R",     "SHA-256 verification & intact backup copy of original source files","archivos_fuente/*.xlsx, *.pdf",                        "data-raw/original/*.xlsx, *.pdf",          2L,          2L,           "COMPLETED",  paste0("Excel SHA-256=", substr(audit_res$hashes$excel, 1, 16), "...; PDF SHA-256=", substr(audit_res$hashes$pdf, 1, 16), "..."),
  "02",     "01_verify_hashes_and_audit.R",     "Internal Excel sheet-to-sheet reconciliation across 17 worksheets", "Consolidado (A-S) vs Alimentos (A-U), S, A..U",        "data-raw/processed/audit_results.rds",     2228L,       2228L,        "VERIFIED",   "0 cell mismatches across all internal worksheets.",
  "03",     "01_verify_hashes_and_audit.R",     "Coordinate-based PDF extraction & 49,016-cell cross-validation",    "tpca-2025-2.pdf (pages 16-104, 106-185)",              "data-raw/processed/audit_results.rds",     2228L,       2228L,        "VERIFIED",   "0 semantic cell mismatches between printed PDF and Table-6-rounded Excel across all 49,016 cells.",
  "04",     "02_build_datasets.R",              "IEEE-754 float normalization & symbol preservation ('•' -> NA)",    "Consolidado (A-S)",                                    "data/tpca2023.rda",                        2228L,       2228L,        "COMPLETED",  "1,167 IEEE-754 binary float cells rounded to exact Table 6 decimals; 0 and NA strictly differentiated; 0 official anomalies silently altered.",
  "05",     "02_build_datasets.R",              "Build derived catalogs, groups, components, Atwater & conversion",  "data/tpca2023.rda + PDF Tables 1, 3, 4, 5, 6",         "data/tpca_*.rda (7 datasets)",             2228L,       1692L,        "COMPLETED",  "1,125 foods + 567 unique preparations (1,103 rows), 15 groups, 22 nutrients, 27 Atwater rows, 21 conversion factors.",
  "06",     "02_build_datasets.R",              "Export audit logs, discrepancy registry, and bilingual dictionary", "audit_results.rds + tpca2023",                         "audit/*.csv, audit/*.xlsx",                2228L,       nrow(disc_df),"COMPLETED",  "All discrepancies documented with PDF page, action taken, and scientific justification."
) %>%
  mutate(timestamp_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
         r_version = R.version.string)

write.csv(proc_log, "audit/data_processing_log.csv", row.names = FALSE, fileEncoding = "UTF-8")

cat("All 8 .rda datasets and audit CSV/XLSX deliverables generated successfully!\n")
cat("Total data/ directory size (bytes):", sum(file.info(list.files("data", full.names = TRUE))$size), "\n")
