# PeruFoodComp: An Open-Source R Package and Interactive Dashboard for Peruvian Food Composition Data

**Author:** Akram Hernández-Vásquez$^{1,*}$

$^{1}$ Independent Software Developer and Maintainer of `PeruFoodComp`  
$^{*}$ Corresponding author: Akram Hernández-Vásquez

> **Note on Primary Data Authorship:** The underlying nutritional composition data implemented in `PeruFoodComp` originate exclusively from the *Tablas Peruanas de Composición de Alimentos 2023* (11th digital edition, March 2025; ISBN 978-612-310-178-7), authored by María Mercedes Reyes García, Víctor Iván Gómez Sánchez Prieto, and Cecilia Mirtha Espinoza Barrientos at the Centro Nacional de Alimentación, Nutrición y Vida Saludable (CENAN), Instituto Nacional de Salud (INS), Ministerio de Salud del Perú (MINSA). `PeruFoodComp` is an independent scientific software implementation and does not imply institutional endorsement by INS or MINSA.

---

## Abstract

**Background:** National food composition tables are foundational instruments for dietary intake assessment, nutritional epidemiology, recipe formulation, and public-health nutrition policy. In Peru, the *Tablas Peruanas de Composición de Alimentos 2023* (TPCA 2023; 11th digital edition, reproduced March 2025 by the Instituto Nacional de Salud and Ministerio de Salud) compile analytical and survey-derived composition profiles for 1,125 individual foods and 567 prepared dishes. However, their distribution primarily as a 187-page PDF document poses practical barriers to reproducible programmatic analysis, large-scale 24-hour dietary recall linkage, and automated quality auditing.

**Results:** We developed `PeruFoodComp` (v0.1.0), an open-source R package and bilingual (`ES`/`EN`) interactive Shiny application (**PeruFoodComp Explorer**) engineered to CRAN standards. Prior to package construction, all 2,228 published rows across 22 nutritional components (49,016 nutrient cells) were cross-validated cell-by-cell against an independent bounding-box coordinate extraction of the official PDF, achieving zero semantic cell discrepancies after normalizing 1,167 IEEE-754 binary floating-point serialization strings to the official decimal precision of TPCA Table 6. Primary-source mathematical anomalies (e.g., 55 kilocalorie-to-kilojoule conversion discrepancies and 2 records where reported available carbohydrates exceed total carbohydrates) were preserved verbatim without silent alteration and documented in an auditable registry. `PeruFoodComp` exposes eight structured data objects (`tpca2023`, catalogs, FAO/INFOODS component metadata, specific Atwater factors, and nitrogen conversion factors) and 52 analytical functions spanning accent-insensitive food search, multi-basis nutrient and energy calculation, multivariate similarity, recipe nutrient accounting, high-throughput dietary recall linkage and observed intake estimation, colinearity-checked multivariate statistics, colorblind-safe `ggplot2` visualizations, and attribution-preserving data exports.

**Conclusions:** `PeruFoodComp` bridges official Peruvian food composition data with reproducible R workflows and interactive visual exploration while upholding strict separation between primary data authorship and independent software engineering.

**Keywords:** Food composition tables; Peru; Nutritional epidemiology; Dietary assessment; R package; Shiny dashboard; INFOODS; Reproducible research.

---

## 1. Introduction

Accurate food composition databases are essential infrastructure for translating food consumption records into quantitative energy, macronutrient, and micronutrient intake estimates. In Peru, systematic food composition compilation began in 1952 with the seminal publication of 321 foods led by Carlos Collazos Chiriboga (Collazos Chiriboga et al., 1952). Over seven decades, the Centro Nacional de Alimentación, Nutrición y Vida Saludable (CENAN) of the Instituto Nacional de Salud (INS), Ministerio de Salud del Perú (MINSA), has expanded this national reference to reflect Peru's diverse Andean, Amazonian, and coastal food systems as well as urbanized out-of-home culinary preparations.

The *Tablas Peruanas de Composición de Alimentos 2023* (11th digital edition, reproduced in March 2025; Reyes García et al., 2023) provide composition values for 1,125 foods across 14 food groups (`A` through `U`) and 567 prepared dishes in Group `S` (*Alimentos preparados*), reporting energy in kilocalories (`kcal`) and kilojoules (`kJ`) alongside 20 macro- and micronutrient components mapped to International Network of Food Data Systems (FAO/INFOODS) identifiers (FAO/LATINFOODS, 2002; FAO, 2005).

---

## 2. Statement of Need

Despite the scientific value and open public availability of TPCA 2023, researchers, nutritional epidemiologists, dietitians, and biostatisticians face recurrent operational challenges when using static PDF tables or ad-hoc spreadsheets:

1. **Manual Transcription and Extraction Errors:** Multi-page tables containing merged preparation cells across five socioeconomic strata (`A`--`E`), bullet symbols (`•`) for unreported determinations, and footnote asterisks are prone to column-shift and copy-paste errors.
2. **Conflation of Missing Values and True Zeros:** Unreported nutrient values (`•`) are frequently miscoded as `0` in informal spreadsheets, biasing micronutrient intake distributions downward.
3. **Lack of Reproducible Survey Linkage Pipelines:** Linking 24-hour dietary recalls (`R24h`), food diaries, or quantitative food frequency questionnaires (`FFQ`) to official TPCA codes requires consistent handling of Spanish diacritics, regional synonyms, and ambiguous multi-stratum prepared dishes.
4. **Absence of Integrated Quality Auditing and Attribution Tooling:** Primary food composition compilations occasionally contain internal rounding or typographical inconsistencies that must be transparently flagged rather than silently overwritten, while ensuring permanent bibliographic credit to the original authors and institutions.

`PeruFoodComp` directly addresses these needs within the R statistical computing ecosystem (R Core Team, 2026) and provides a no-code bilingual interface (**PeruFoodComp Explorer**) for practitioners and educators.

---

## 3. Data Sources

`PeruFoodComp` relies exclusively on the official 11th digital edition of the *Tablas Peruanas de Composición de Alimentos 2023* (Reyes García et al., 2023; ISBN `978-612-310-178-7`; Biblioteca Nacional del Perú Legal Deposit `N.° 2025-02396`; 187 pages). No external national or international food composition databases were merged into the package.

The primary publication comprises two structural domains:

- **Individual Foods (Groups `A`--`U`, PDF pages 16--104):** 1,125 foods expressed per 100 g of edible portion across 14 groups: Cereals (`A`, 198), Vegetables (`B`, 133), Fruits (`C`, 170), Fats/oils/oilseeds (`D`, 49), Fish/shellfish (`E`, 103), Meats (`F`, 134), Milk/dairy (`G`, 38), Beverages (`H`, 32), Eggs (`J`, 16), Sugary products (`K`, 8), Miscellaneous (`L`, 51), Infant foods (`Q`, 18), Legumes (`T`, 88), and Tubers/roots (`U`, 87). Items imputed by CENAN from external regional tables (INCAP 2012, Bolivian 2005, Uruguayan 2002, and FAO tables) carry one to four footnote asterisks (`*`--`****`).
- **Prepared Foods and Dishes (Group `S`, PDF pages 106--185):** 567 unique dish codes classified into five subgroups—Entradas (`SE`, 144), Segundos (`SS`, 377), Refrescos (`SR`, 20), Bebidas para desayuno (`SB`, 9), and Postres (`SP`, 17)—expanding into **1,103 records**. Most entries derive from the CENAN--INEI out-of-home menu survey (*Encuesta para medir la composición nutricional de los principales alimentos consumidos fuera del hogar*, ENCONUT 2013; INEI, 2013) across 1,738 restaurants in Lima Metropolitana and Callao stratified by socioeconomic levels `A` through `E`, complemented by 53 laboratory-analyzed dishes marked with `*`.

Additionally, food-specific Atwater energy factors (TPCA Table 4, p. 8; adapted from FAO, 2005) and Kjeldahl nitrogen-to-protein conversion factors (TPCA Table 5, p. 8; adapted from Jones, 1941) were transcribed verbatim into dedicated reference datasets.

---

## 4. Data Processing and Standardization

Original source files (`Tablas_Peruanas_Composicion_Alimentos_A_S.xlsx` and `tpca-2025-2.pdf`) were preserved unmodified and verified via SHA-256 cryptographic digests. A numbered reproducible pipeline (`data-raw/scripts/01_verify_hashes_and_audit.R` through `06_cran_check_and_pkgdown.R`) executes four stages:

1. **Independent Coordinate Extraction and Cross-Validation:** Using `pdftools::pdf_data()`, word-level `(x, y)` bounding boxes were parsed across all 170 data table pages (pages 16--104 and 106--185), reconstructing all 2,228 rows and comparing every cell against all 17 data worksheets of the Excel source.
2. **Precision Normalization:** Binary IEEE-754 floating-point artifacts in Excel XML storage (1,167 cells such as `9.199999999999999` corresponding to printed `9.2`) were rounded to the exact component-specific decimal precision specified in TPCA Table 6 (0, 1, or 2 decimals). Following rounding, **0 mismatches** remained across all 49,016 nutrient cells between Excel and the printed PDF.
3. **Preservation of Official Symbols and Anomalies:** Values printed as `0`, `0.0`, or `0.00` (defined on PDF p. 12 as absent or trace below the analytical limit of detection) are stored as numeric `0`, whereas bullet symbols (`•`, defined as unreported or unknown, as well as `<CARTBQ>` omitted in Group `S`) are stored strictly as `NA_real_`. Primary-source mathematical anomalies were retained unchanged and logged in `audit/data_discrepancies.csv`.
4. **Standardized Naming and Primary Key Generation:** Variables were standardized to English `snake_case` while preserving official Spanish food denominations verbatim (`food_name` and asterisk-stripped `food_name_clean`). A deterministic primary key (`record_id`, e.g., `"A1"`, `"SE1_A"`) uniquely identifies all 2,228 rows without altering official printed `food_code` strings (`"A 1"`, `"SE 1"`).

---

## 5. Software Architecture

`PeruFoodComp` follows standard CRAN package architecture with `xz`-compressed lazy-loaded `.rda` objects (~103 KB total in `data/`) and eight modular R source files:

- **Data Layer (`data/` & `R/data.R`):** Primary table `tpca2023` (2,228 × 36) and seven non-redundant companion objects (`tpca_foods`, `tpca_preparations`, `tpca_groups`, `tpca_components`, `tpca_metadata`, `tpca_atwater`, `tpca_conversion`).
- **Analytical Core (`R/`):** Pure-ASCII UTF-8 escaped R modules covering food querying (`food_query.R`), nutrient/energy scaling (`food_calculate.R`), comparison and multivariate similarity (`food_compare.R`), recipe formulation (`recipe_analysis.R`), epidemiological dietary intake (`dietary_intake.R`), collinearity-screened statistics (`food_stats.R`), `ggplot2` visualization (`plots.R`), and data quality/export (`data_quality.R`).
- **Interactive Presentation Layer (`inst/shiny/app.R` & `R/run_dashboard.R`):** A `bslib` Bootstrap 5 Shiny application invoking the package's exported R functions directly to guarantee numerical identity between scripted and interactive workflows.

---

## 6. Package Functionalities

Table 1 summarizes the functional modules implemented in `PeruFoodComp`:

| Module | Exported Functions | Key Methodological Features |
|---|---|---|
| Query & Exploration | `food_data()`, `food_search()`, `food_get()`, `food_groups()`, `food_filter()`, `food_preparations()`, `nutrient_info()`, `food_metadata()`, `food_citation()` | Case/tilde-insensitive search; transparent fuzzy candidates; never auto-picks ambiguous items. |
| Nutrient & Energy Calculation | `food_calculate()`, `food_energy()`, `food_macros()`, `food_micros()`, `food_density()`, `food_energy_distribution()` | Scaling per `100g`, consumed `grams`, `portion`, `100kcal`, `1000kcal`; contrasts reported vs. Atwater energy. |
| Comparison & Similarity | `food_compare()`, `food_rank()`, `food_top()`, `food_bottom()`, `food_ratio()`, `food_similar()`, `food_substitute()` | Z-score, robust, and min-max scaling; Euclidean, Manhattan, and cosine distances with non-equivalence caveats. |
| Recipe Analysis | `recipe_calculate()`, `recipe_serving()`, `recipe_compare()`, `recipe_contribution()` | Separates total, per-serving, and per-100 g final weights; optional user yield/retention; warns on missing (`NA`) ingredient nutrients. |
| Nutritional Epidemiology | `food_match()`, `intake_calculate()`, `intake_summary()`, `intake_groups()`, `intake_sources()`, `intake_density()`, `intake_check()`, `intake_coverage()` | Deduplicated key matching for large surveys; supports `R24h`, diaries, and `FFQ` frequencies; flags missing data and distinguishes observed vs. usual intake. |
| Multivariate Statistics | `food_stats()`, `food_percentiles()`, `food_correlation()`, `food_pca()`, `food_cluster()` | Automatically screens deterministically collinear pairs (`kcal`/`kJ`, CHO sum, 100 g proximate closure). |
| Scientific Visualization | `plot_food()`, `plot_compare()`, `plot_rank()`, `plot_density()`, `plot_heatmap()`, `plot_radar()`, `plot_correlation()`, `plot_pca()`, `plot_groups()`, `plot_energy()`, `plot_sources()`, `plot_missing()`, `theme_tpca()` | Editable `ggplot2` objects; Okabe-Ito and Viridis palettes; automatic INS/MINSA/CENAN source captions. |
| Data Quality & Export | `data_validate()`, `data_missing()`, `data_coverage()`, `data_duplicates()`, `data_dictionary()`, `data_check_energy()`, `data_export()` | Reproducible validation rules; `.xlsx`, `.csv`, and `.rds` exports with embedded attribution metadata. |

---

## 7. Interactive Dashboard (`PeruFoodComp Explorer`)

Launched via `run_dashboard()`, **PeruFoodComp Explorer** organizes 11 interactive modules (*Overview*, *Food Explorer*, *Nutrient Calculator*, *Food Comparison*, *Nutrient Ranking*, *Recipe Builder*, *Dietary Assessment*, *Food Analytics*, *Data Quality*, *Data Download*, and *About and Credits*). Key features include real-time Spanish/English toggling, light/dark theme switching, interactive `plotly` and `DT` components, vector/raster figure export (`PNG`, `SVG`, `PDF`), live generation of reproducible R code snippets for every interactive analysis, permanent source attribution banners, and 100% local in-memory processing of uploaded dietary survey files without telemetry or external data transmission.

---

## 8. Validation and Quality Assurance

Quality assurance combined automated software testing with exhaustive primary-source auditing:

1. **Primary-Source Audit Findings:** Across 2,228 records and 49,016 nutrient cells, group totals matched Table 1 of the official PDF (p. 5) with 100% exactness (1,125 foods + 567 unique preparations). Internal consistency checks on the unmodified official values identified 55 records with `|energy_kj - round(energy_kcal * 4.184)| > 2 kJ` (e.g., `L 31` turmeric powder: `324 kcal` vs. `2438 kJ`, expected `1356 kJ`), 2 records where available carbohydrates exceed total carbohydrates by `0.1 g` (`SE 32` Stratum `A` and `SP 1` Stratum `A`), 279 records with `|carbohydrate_available - (carbohydrate_total - fiber)| > 0.2 g` (predominantly ENCONUT survey preparations), 807 records with proximate sums outside `[95, 105] g/100 g` (797 in Group `S` survey preparations and 10 in Groups `D`, `E`, and `L`), and 2 pairs of distinct official codes sharing an identical clean Spanish name (`"Cebiche de pescado"` in `SE 25` vs. `SS 59`; `"Chicha de jora"` in `H 4` vs. `SR 18`).
2. **Automated `testthat` Suite and Manual Regression Checks:** Unit and regression tests verify exact agreement against hand-checked PDF entries across pages 16, 20, 104, 173, and 185, `0` vs. `NA` propagation, multi-basis scaling, recipe arithmetic, ambiguity rejection, large-dataset scaling (25,000 simulated recall rows), metadata-preserving exports, citation presence, and Shiny initialization.

---

## 9. Applications in Nutritional Epidemiology

In epidemiological surveys (such as 24-hour recalls and weighed food records), `food_match()` accelerates coding while preventing silent errors when free-text descriptions match multi-stratum Group `S` dishes or shared dish names. Once verified via `manual_map`, `intake_calculate()`, `intake_summary()`, `intake_groups()`, `intake_sources()`, and `intake_density()` quantify observed daily and participant-level intakes, food-group caloric shares, and population nutrient contributors (e.g., heme-rich local sources of iron such as *sangrecita*, `F 29`, alongside native Andean grains such as *kiwicha*, `A 1`, and *quinua*, `A 56`).

---

## 10. Limitations

1. **Inherent Missingness in Primary Tables:** Analytical coverage varies across nutrients in TPCA 2023—while energy and major proximates exceed 99% completeness, several micronutrients (notably `folate` in individual foods and `carotene_equivalents`, which is omitted in Group `S`) have substantial unreported (`NA`) proportions. Observed intake sums for partially reported nutrients therefore represent lower bounds unless external imputation is performed transparently by the analyst.
2. **Absence of Official Cooking Retention Factors:** TPCA 2023 does not publish thermal nutrient retention tables; `recipe_calculate()` requires user-supplied retention and yield factors when modeling cooked losses from raw ingredients.
3. **Geographic Scope of Group `S`:** Group `S` ENCONUT preparation profiles reflect out-of-home establishments sampled in Lima Metropolitana and Callao across socioeconomic strata `A`--`E` and may not capture regional household recipes across rural Peru.
4. **Observed vs. Usual Intake:** `intake_summary()` computes observed recall-day totals and within-person arithmetic means; estimating usual intake distributions or population prevalence parameters requires external measurement-error modeling and complex survey design weights.

---

## 11. Conclusions

`PeruFoodComp` delivers a rigorous, audited, and user-friendly R software infrastructure and interactive Shiny dashboard for the 2023 Peruvian Food Composition Tables. By combining cell-level fidelity to the official INS/MINSA/CENAN source, transparent anomaly logging, epidemiological linkage safeguards, and permanent intellectual property attribution, the package supports reproducible nutrition science and public-health research in Peru and Latin America.

---

## 12. Software Availability

- **Package Name:** `PeruFoodComp` (version `0.1.0`)
- **Repository:** https://github.com/ahernandezv/PeruFoodComp
- **Documentation Website:** https://ahernandezv.github.io/PeruFoodComp/
- **Programming Language:** R (`>= 4.1.0`)
- **Software License:** MIT License (applicable strictly to the R software code, statistical functions, visualizations, documentation, and Shiny dashboard)
- **Interactive Dashboard:** `PeruFoodComp Explorer` (`PeruFoodComp::run_dashboard()`)

---

## 13. Data Availability

The primary publication *Tablas Peruanas de Composición de Alimentos 2023* (11th digital edition, March 2025; ISBN `978-612-310-178-7`) is publicly available free of charge from the Instituto Nacional de Salud del Perú at <https://www.ins.gob.pe>, which expressly authorizes total or partial reproduction provided the source is cited (*"Se autoriza su reproducción total o parcial, siempre y cuando se cite la fuente"*, p. 2). All standardized datasets (`data/*.rda`) and reproducible processing/audit scripts (`data-raw/scripts/`) are bundled in the `PeruFoodComp` project repository.

---

## 14. Author Contributions

- **Akram Hernández-Vásquez:** Conceptualization of the software package, source data auditing and PDF cross-validation scripts, FAO/INFOODS data standardization, statistical and nutritional epidemiology function development, `ggplot2` visualization module, `PeruFoodComp Explorer` Shiny dashboard engineering, automated testing, technical documentation, and manuscript drafting.
- *Note:* Authorship of the primary food composition data belongs exclusively to María Mercedes Reyes García, Víctor Iván Gómez Sánchez Prieto, Cecilia Mirtha Espinoza Barrientos, and the technical teams of CENAN, INS, and MINSA (with INEI for ENCONUT Group `S` survey data).

---

## 15. Acknowledgments

We gratefully acknowledge the intellectual and analytical work of María Mercedes Reyes García, Víctor Iván Gómez Sánchez Prieto, Cecilia Mirtha Espinoza Barrientos, and all laboratory professionals and technicians at the Centro Nacional de Alimentación, Nutrición y Vida Saludable (CENAN), Instituto Nacional de Salud (INS), and Ministerio de Salud del Perú (MINSA) who produced and maintained the *Tablas Peruanas de Composición de Alimentos* from 1952 through the 2023 edition, as well as the Instituto Nacional de Estadística e Informática (INEI) for the ENCONUT survey collaboration. `PeruFoodComp` was developed independently without institutional funding or endorsement from INS or MINSA.

---

## 16. References

1. Collazos Chiriboga, C., White, P. L., White, H. S., Viñas, E., Alvistur, E., Urquieta, R., Vásquez, J., Dias, C., Quiroz, A., Roca, A., & Hegsted, D. M. (1952). La composición de los alimentos peruanos. *Anales de la Facultad de Medicina*, Universidad Nacional Mayor de San Marcos, 35(2), 290–329.
2. Food and Agriculture Organization of the United Nations (FAO), & LATINFOODS. (2002). *Tabla de Composición de Alimentos de América Latina*. Santiago: Oficina Regional de la FAO para América Latina y el Caribe.
3. Food and Agriculture Organization of the United Nations (FAO). (2005). *Food Energy: Methods of Analysis and Conversion Factors. Report of a Technical Workshop*. FAO Food and Nutrition Paper No. 77. Rome: FAO.
4. Instituto Nacional de Estadística e Informática (INEI). (2013). *Encuesta para medir la composición nutricional de los principales alimentos consumidos fuera del hogar (ENCONUT 2013)*. Lima: INEI & CENAN-INS.
5. Jones, D. B. (1941). *Factors for Converting Percentages of Nitrogen in Foods and Feeds into Percentages of Proteins*. USDA Circular No. 183. Washington, DC: United States Department of Agriculture.
6. R Core Team. (2026). *R: A Language and Environment for Statistical Computing*. Vienna, Austria: R Foundation for Statistical Computing. https://www.R-project.org/
7. Reyes García, M. M., Gómez Sánchez Prieto, V. I., & Espinoza Barrientos, C. M. (2023). *Tablas peruanas de composición de alimentos* (11.ª ed. digital, marzo 2025). Lima: Ministerio de Salud, Instituto Nacional de Salud, Centro Nacional de Alimentación, Nutrición y Vida Saludable. 187 p. ISBN 978-612-310-178-7.
