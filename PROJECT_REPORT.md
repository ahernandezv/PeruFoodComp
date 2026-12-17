# INFORME EJECUTIVO FINAL DEL PROYECTO: `PeruFoodComp` (v0.1.0)

## 1. Resumen Ejecutivo

Se ha diseñado, auditado, desarrollado, documentado y validado integralmente el paquete científico de R **`PeruFoodComp`** (*Peruvian Food Composition Data and Analysis Tools*, versión `0.1.0`) junto con su aplicación interactiva bilingüe Shiny **`PeruFoodComp Explorer`**, dedicados exclusivamente a las **Tablas Peruanas de Composición de Alimentos 2023** (11.ª edición digital, reproducida en marzo de 2025; ISBN `978-612-310-178-7`; Ministerio de Salud del Perú [MINSA], Instituto Nacional de Salud [INS], Centro Nacional de Alimentación, Nutrición y Vida Saludable [CENAN]).

El proyecto cumple rigurosamente con los estándares internacionales de ingeniería de software científico, FAO/INFOODS y políticas vigentes de CRAN, manteniendo en todo momento:
1. **Fidelidad verificada celda por celda** respecto al documento PDF oficial (49,016 celdas auditadas con 0 discrepancias semánticas y 0 modificaciones silenciosas de valores oficiales).
2. **Atribución permanente y diferenciación estricta de propiedad intelectual** entre los autores e instituciones de los datos primarios (Reyes García, Gómez Sánchez Prieto y Espinoza Barrientos; INS/MINSA/CENAN) y el desarrollador del software (Akram Hernández-Vásquez), incluyendo declaración explícita de independencia institucional.
3. **Calidad técnica lista para producción:** `211` pruebas unitarias y de regresión aprobadas (`0` fallos), `0 errors` y `0 warnings` en `R CMD check --as-cran` (solo la nota administrativa `New submission`), paquete instalable `PeruFoodComp_0.1.0.tar.gz` (`703 KB`) verificado en instalación limpia y sitio web `pkgdown` completo (`90` páginas HTML).

---

## 2. Actividades Realizadas

1. **Inspección no destructiva y preservación criptográfica:** Verificación SHA-256 de los dos archivos originales en `archivos_fuente/` (`Tablas_Peruanas_Composicion_Alimentos_A_S.xlsx` y `tpca-2025-2.pdf`) y respaldo idéntico en `data-raw/original/` sin alterar los archivos fuente.
2. **Extracción bibliográfica y verificación legal (pág. 2 del PDF):** Verificación directa de autores, instituciones, edición digital (11.ª ed. digital, marzo 2025), ISBN (`978-612-310-178-7`), Depósito Legal BNP (`N.° 2025-02396`) y cláusula expresa de distribución gratuita y reproducción autorizada con citación de fuente.
3. **Auditoría integral Excel vs. PDF (49,016 celdas):** Desarrollo de un extractor independiente basado en coordenadas `(x, y)` (`pdftools::pdf_data()`) sobre las 170 páginas de tablas del PDF (págs. 16–104 y 106–185), reconciliación frente a las 17 hojas de datos del libro Excel y evaluación exhaustiva de completitud, valores cero/trazas, duplicados, balance proximal, balance de carbohidratos y conversión energética (`kcal` vs. `kJ` y Atwater).
4. **Pipeline reproducible de datos (`data-raw/scripts/01` a `06`):** Estandarización a 8 objetos `.rda` comprimidos con `xz` (`103 KB` en total) y generación de los 5 entregables de auditoría en `audit/`.
5. **Ingeniería de módulos funcionales en R (`R/`):** Implementación en código ASCII puro (con escapes Unicode `\uXXXX`) de **52 funciones exportadas** organizadas en 8 módulos científicos más el lanzador del dashboard.
6. **Identidad visual científica (`man/figures/` e `inst/shiny/www/`):** Creación programática reproducible de logotipos hexagonales, logotipos horizontales y favicons en SVG y PNG (versiones para fondo claro y oscuro) sin emplear emblemas gubernamentales ni logotipos del INS/MINSA.
7. **Desarrollo de `PeruFoodComp Explorer` (`inst/shiny/app.R`):** Aplicación Shiny moderna con `bslib` (Bootstrap 5), bilingüe (`ES`/`EN`), con selector de modo claro/oscuro, 11 módulos especializados conectados al mismo motor de funciones del paquete, exportación de gráficos (`PNG`, `SVG`, `PDF`) y tablas con atribución, generación en vivo de código R reproducible y procesamiento local sin telemetría.
8. **Documentación integral:** 60 archivos `.Rd` vía `roxygen2`, 10 viñetas temáticas en inglés, 1 guía rápida en español, `README.md` compilado desde `README.Rmd` con datos reales, `USER_MANUAL.md` y sitio web `pkgdown` completo en `docs/`.
9. **Validación, pruebas y verificación CRAN:** Suite `testthat` con 211 pruebas, validación cruzada manual frente al PDF, prueba de rendimiento con 25,000 registros dietarios, compilación de `PeruFoodComp_0.1.0.tar.gz`, ejecución de `R CMD check --as-cran` e instalación limpia aislada.
10. **Manuscrito científico, registro metodológico y control de versiones Git local:** Redacción del borrador completo del artículo científico y evaluación de revistas objetivo en `manuscript/`, registro de decisiones metodológicas (`METHODOLOGY_DECISIONS.md`), configuración CI (`.github/workflows/R-CMD-check.yaml`) y repositorio Git local inicializado sin envíos externos.

---

## 3. Archivos y Directorios Generados

- **Raíz del paquete CRAN:** `DESCRIPTION`, `NAMESPACE`, `LICENSE`, `LICENSE.md`, `README.Rmd`, `README.md`, `NEWS.md`, `.Rbuildignore`, `.gitignore`, `PeruFoodComp.Rproj`, `_pkgdown.yml`, `cran-comments.md`, `PeruFoodComp_0.1.0.tar.gz`.
- **Documentación ejecutiva y técnica adicional:** `PROJECT_REPORT.md`, `CRAN_CHECK_REPORT.md`, `METHODOLOGY_DECISIONS.md`, `USER_MANUAL.md`.
- **Datos validados (`data/`):** `tpca2023.rda`, `tpca_foods.rda`, `tpca_preparations.rda`, `tpca_groups.rda`, `tpca_components.rda`, `tpca_metadata.rda`, `tpca_atwater.rda`, `tpca_conversion.rda`.
- **Pipeline reproducible (`data-raw/`):**
  - `data-raw/original/`: Copias íntegras verificadas por SHA-256 de los archivos fuente.
  - `data-raw/processed/`: `tpca2023_validated.csv`, `audit_results.rds`, `rcmdcheck_results.rds`.
  - `data-raw/scripts/`: `01_verify_hashes_and_audit.R`, `02_build_datasets.R`, `03_render_audit_report.R`, `04_generate_visual_identity.R`, `05_test_and_readme.R`, `06_cran_check_and_pkgdown.R`.
- **Entregables de auditoría (`audit/`):** `audit_report.html` (y fuente `audit_report.Rmd`), `audit_summary.xlsx`, `data_discrepancies.csv`, `data_dictionary.xlsx`, `data_processing_log.csv`.
- **Código fuente R (`R/`):** `PeruFoodComp-package.R`, `data.R`, `utils-internal.R`, `food_query.R`, `food_calculate.R`, `food_compare.R`, `recipe_analysis.R`, `dietary_intake.R`, `food_stats.R`, `plots.R`, `data_quality.R`, `run_dashboard.R`.
- **Atribución, datos externos y Shiny (`inst/`):** `inst/CITATION`, `inst/ATTRIBUTION`, `inst/COPYRIGHTS`, `inst/extdata/audit_discrepancy_summary.csv`, `inst/extdata/audit_flagged_records.csv`, `inst/shiny/app.R`, `inst/shiny/www/*`.
- **Manuales `.Rd` e identidad visual (`man/`):** 60 archivos `.Rd` y `man/figures/` (`logo.svg`, `logo.png`, `logo-dark.svg`, `logo-dark.png`, `logo-horizontal.svg`, `logo-horizontal.png`, `logo-horizontal-dark.svg`, `logo-horizontal-dark.png`, `favicon.svg`, `favicon.png`, `README-readme-rank-iron-1.png`).
- **Viñetas (`vignettes/`):** 11 archivos `.Rmd` (10 en inglés + `guia-rapida-es.Rmd`).
- **Pruebas (`tests/`):** `tests/testthat.R` y 5 archivos modulares en `tests/testthat/`.
- **Sitio web (`docs/`):** 90 páginas HTML e índices generados por `pkgdown::build_site()`.
- **Manuscrito científico (`manuscript/`):** `manuscript_PeruFoodComp.md` y `journal_suitability_evaluation.md`.
- **Integración continua (`.github/workflows/`):** `R-CMD-check.yaml`.

---

## 4. Indicadores de la Base de Datos Validada

- **Número de alimentos individuales validados (Grupos A–U):** **1,125 alimentos** distribuidos en 14 grupos alimentarios (`A`: 198, `B`: 133, `C`: 170, `D`: 49, `E`: 103, `F`: 134, `G`: 38, `H`: 32, `J`: 16, `K`: 8, `L`: 51, `Q`: 18, `T`: 88, `U`: 87) — concordancia del **100%** con la Tabla 1 (pág. 5) del PDF oficial.
- **Número de preparaciones validadas (Grupo S):** **567 códigos únicos de preparaciones** distribuidos en 5 subgrupos (`SE` Entradas: 144, `SS` Segundos: 377, `SR` Refrescos: 20, `SB` Bebidas para desayuno: 9, `SP` Postres: 17), expandidos en **1,103 registros** por estrato socioeconómico (`A`–`E`, encuesta ENCONUT INEI-CENAN) y preparaciones analizadas químicamente en laboratorio (`*`, 53 ítems) — concordancia del **100%** con las páginas 4–5 y 106–185 del PDF oficial.
- **Total general en `tpca2023`:** **2,228 registros** (`1,692` códigos oficiales únicos) × **36 variables**.
- **Número de componentes nutricionales validados:** **22 componentes** (`energy_kcal`, `energy_kj`, `water`, `protein`, `fat`, `carbohydrate_total`, `carbohydrate_available`, `fiber`, `ash`, `calcium`, `phosphorus`, `zinc`, `iron`, `sodium`, `potassium`, `carotene_equivalents`, `vitamin_a`, `thiamin`, `riboflavin`, `niacin`, `vitamin_c`, `folate`), validados contra las Tablas 3 y 6 (págs. 7 y 10) del PDF oficial.

---

## 5. Síntesis de Discrepancias Encontradas en la Auditoría

1. **Correspondencia Excel vs. PDF oficial:** **0 discrepancias** entre el PDF impreso y el libro Excel (en las `49,016` celdas nutricionales, páginas y estratos) una vez redondeadas las **1,167 celdas** que presentaban serialización binaria IEEE-754 en Excel (ej. `9.199999999999999` para `9.2`) al número exacto de decimales de la Tabla 6. También se verificaron **0 discrepancias** internas entre `Consolidado (A-S)`, `Alimentos (A-U)`, `S - Preparados` y las 14 hojas individuales por grupo.
2. **Anomalías internas de la publicación oficial (preservadas sin modificación silenciosa y documentadas en `audit/data_discrepancies.csv`):**
   - **Inconsistencias de conversión energética `kcal` vs. `kJ` (`|energy_kj - round(energy_kcal * 4.184)| > 2 kJ`):** **55 registros** (destacando `L 31` *Azafrán de raíz, cúrcuma o palillo en polvo*, pág. 87: `324 kcal` vs. `2438 kJ`, esperado `1356 kJ`; y `F 47` *Chicharrón de cerdo, cocido*, pág. 69: `602 kcal` vs. `2720 kJ`, esperado `2519 kJ`).
   - **Carbohidratos disponibles mayores que carbohidratos totales:** **2 registros** (`SE 32` Estrato `A` *Chilcano de pescado*, pág. 111: `0.6 g` vs. `0.5 g`; `SP 1` Estrato `A` *Arroz con leche*, pág. 182: `34.0 g` vs. `33.9 g`).
   - **Diferencias de balance de carbohidratos (`|disponibles - (totales - fibra)| > 0.2 g`):** **279 registros** (concentrados en preparaciones de la encuesta ENCONUT del Grupo S).
   - **Suma proximal (`agua + proteína + grasa + carbohidratos totales + cenizas`) fuera de `[95, 105] g/100 g`:** **807 registros** (`797` en preparaciones del Grupo S, `7` margarinas en Grupo D, `E 69`, `L 26` y `L 29` extracto de vainilla con etanol).
   - **Nombres limpios idénticos asignados a códigos oficiales distintos:** **4 registros (2 pares)** (`"Cebiche de pescado"` en `SE 25` vs. `SS 59`; `"Chicha de jora"` en `H 4` vs. `SR 18`).
   - **Divergencias grandes (`> 35 kcal` y `> 20%`) entre `energy_kcal` reportada y Atwater general:** **32 registros** (explicados por factores específicos de Atwater, contenido alcohólico o estimaciones de encuesta en Grupo S).

---

## 6. Funciones Implementadas y Funciones Pendientes

### Funciones y Objetos Exportados (`60` en total: `8` datasets + `52` funciones)
- **Datasets (8):** `tpca2023`, `tpca_foods`, `tpca_preparations`, `tpca_groups`, `tpca_components`, `tpca_metadata`, `tpca_atwater`, `tpca_conversion`.
- **Consulta y exploración (9):** `food_data()`, `food_search()`, `food_get()`, `food_groups()`, `food_filter()`, `food_preparations()`, `nutrient_info()`, `food_metadata()`, `food_citation()`.
- **Cálculo nutricional y energético (6):** `food_calculate()`, `food_energy()`, `food_macros()`, `food_micros()`, `food_density()`, `food_energy_distribution()`.
- **Comparación, ranking y similitud (7):** `food_compare()`, `food_rank()`, `food_top()`, `food_bottom()`, `food_ratio()`, `food_similar()`, `food_substitute()`.
- **Análisis de recetas (4):** `recipe_calculate()`, `recipe_serving()`, `recipe_compare()`, `recipe_contribution()` (más método S3 `print.tpca_recipe`).
- **Epidemiología nutricional e ingesta (8):** `food_match()`, `intake_calculate()`, `intake_summary()`, `intake_groups()`, `intake_sources()`, `intake_density()`, `intake_check()`, `intake_coverage()`.
- **Estadística exploratoria multivariada (5):** `food_stats()`, `food_percentiles()`, `food_correlation()`, `food_pca()`, `food_cluster()`.
- **Visualización científica `ggplot2` (13):** `theme_tpca()`, `plot_food()`, `plot_compare()`, `plot_rank()`, `plot_density()`, `plot_heatmap()`, `plot_radar()`, `plot_correlation()`, `plot_pca()`, `plot_groups()`, `plot_energy()`, `plot_sources()`, `plot_missing()`.
- **Calidad de datos y exportación (7):** `data_validate()`, `data_missing()`, `data_coverage()`, `data_duplicates()`, `data_dictionary()`, `data_check_energy()`, `data_export()`.
- **Dashboard interactivo (1):** `run_dashboard()`.

### Funciones Pendientes
- **Ninguna (`0` funciones pendientes).** La totalidad de las funcionalidades requeridas en las secciones 4, 7, 8 y 9 fue implementada y verificada.

---

## 7. Resultados de Pruebas, `R CMD check`, Dashboard, Documentación y Licencias

- **Pruebas automatizadas (`testthat`):** **211 pruebas superadas (`PASS 211 | FAIL 0 | ERROR 0 | SKIP 0`)**, abarcando integridad estructural, regresión exacta contra páginas impresas del PDF (págs. 16, 20, 104, 173, 185), manejo diferencial de `0` vs. `NA`, tildes y búsqueda aproximada, escalamiento multi-base, recetas, alertas de datos incompletos, procesamiento de una encuesta simulada de `25,000` filas, gráficos `ggplot2`, exportaciones con metadatos, citas y carga del dashboard.
- **`R CMD check --as-cran`:** **`0 errors` | `0 warnings` | `1 NOTE` (`New submission`)**. Paquete fuente `PeruFoodComp_0.1.0.tar.gz` (`719,797` bytes) instalado y verificado exitosamente en una biblioteca limpia aislada.
- **Estado del dashboard (`PeruFoodComp Explorer`):** 100% operativo mediante `run_dashboard()`, con interfaz bilingüe `ES`/`EN`, modo claro y oscuro, 11 módulos funcionales, exportación de figuras (`PNG`, `SVG`, `PDF`) y resultados, código R reproducible y créditos permanentes.
- **Estado de la documentación:** 100% completada (`60` tópicos `.Rd`, `11` viñetas compiladas, `README.md` ejecutado, `USER_MANUAL.md` y sitio `pkgdown` con `90` archivos HTML en `docs/`).
- **Estado de licencias y atribuciones:** Separación jurídica y académica completa entre la licencia `MIT` del software (Akram Hernández-Vásquez) y la propiedad intelectual de los datos originales (INS / MINSA / CENAN; Reyes García, Gómez Sánchez Prieto y Espinoza Barrientos), bajo autorización oficial expresa de reproducción con citación de fuente y declaración transversal de independencia institucional.

---

## 8. Limitaciones Identificadas

1. **Datos no reportados en la fuente primaria (`NA`):** Algunos micronutrientes presentan proporciones importantes de valores no determinados en la TPCA 2023 (p. ej., `folate` en alimentos individuales y `carotene_equivalents`, cuya columna no se incluye en el Grupo S). Las sumas de ingesta observada para dichos nutrientes representan límites inferiores de los alimentos con dato disponible, por lo que el paquete emite advertencias automáticas e indicadores de cobertura.
2. **Ausencia de factores oficiales de retención térmica en TPCA 2023:** `recipe_calculate()` no inventa factores de retención o rendimiento culinario, permitiendo al investigador suministrarlos explícitamente.
3. **Cobertura geográfica del Grupo S:** Los perfiles estratificados (`A`–`E`) de la encuesta ENCONUT corresponden a establecimientos de Lima Metropolitana y Callao.
4. **Ingesta observada vs. ingesta usual:** `intake_summary()` estima ingesta observada; la estimación de distribuciones de ingesta usual poblacional requiere modelos externos de error de medición (p. ej. NCI/ISU) y ponderadores de diseño muestral complejo.

---

## 9. Instrucciones de Instalación y Ejecución

### Instalación local desde el archivo fuente verificado

```r
install.packages(
  "C:/Users/akram_hernandez/Dropbox/Publicaciones/DOFILES/Paquetes_R/PeruFoodComp/PeruFoodComp_0.1.0.tar.gz",
  repos = NULL,
  type = "source"
)
```

### Ejecución en R

```r
library(PeruFoodComp)

# Consultar referencia oficial de los datos y del software
food_citation()
citation("PeruFoodComp")

# Explorar y calcular nutrientes
food_search("kiwicha")
food_calculate("F 29", grams = 80)

# Lanzar el dashboard interactivo bilingüe PeruFoodComp Explorer
run_dashboard(lang = "es")
```

---

## 10. Recomendaciones Antes del Envío Oficial a CRAN

1. Confirmar o actualizar en `DESCRIPTION` (`Authors@R`) el correo electrónico definitivo del mantenedor (`Akram Hernández-Vásquez`) para recibir el enlace de verificación de envío de CRAN.
2. Validar el `.tar.gz` en `https://win-builder.r-project.org` (R-devel y R-release, donde `pdflatex` está instalado en el servidor de CRAN) para confirmar también la generación del manual PDF sin `--no-manual`.
3. Revisar `cran-comments.md` previo al envío manual autorizado por el desarrollador. Conforme a las directrices recibidas, no se ha realizado ningún envío externo a CRAN ni a GitHub.
