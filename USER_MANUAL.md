# Manual de Usuario / User Manual — PeruFoodComp (v0.1.0)

## 1. Propósito, Alcance y Atribución Obligatoria / Purpose, Scope, and Attribution

`PeruFoodComp` es un paquete científico de R y tablero interactivo Shiny
(**PeruFoodComp Explorer**) dedicado exclusivamente a las **Tablas
Peruanas de Composición de Alimentos 2023** (11.ª edición digital, marzo
de 2025; ISBN `978-612-310-178-7`; Depósito Legal BNP `N.° 2025-02396`).

- **Autores originales de las tablas:** María Mercedes Reyes García;
  Víctor Iván Gómez Sánchez Prieto; Cecilia Mirtha Espinoza Barrientos.
- **Instituciones responsables de la publicación primaria:** Ministerio
  de Salud del Perú (MINSA); Instituto Nacional de Salud (INS); Centro
  Nacional de Alimentación, Nutrición y Vida Saludable (CENAN) —
  Subdirección de Laboratorios de Control de Calidad de Alimentos y
  Nutrición (con participación del INEI en la encuesta ENCONUT para el
  Grupo S).
- **Desarrollador y mantenedor del paquete R y dashboard:** Akram
  Hernández-Vásquez.
- **Independencia institucional:** `PeruFoodComp` es una implementación
  informática independiente; no constituye una nueva tabla oficial ni
  implica respaldo institucional del INS o MINSA.
- **Condiciones de uso y citación:** El documento electrónico original
  es de acceso gratuito en `https://www.ins.gob.pe` y autoriza
  expresamente su reproducción total o parcial citando la fuente. Todo
  usuario debe citar tanto la publicación original del INS/MINSA/CENAN
  como el paquete `PeruFoodComp` (`citation("PeruFoodComp")` o
  [`food_citation()`](reference/food_citation.md)).

------------------------------------------------------------------------

## 2. Instalación y Carga / Installation and Loading

``` r

# Instalación desde el archivo fuente empaquetado (.tar.gz)
install.packages("PeruFoodComp_0.1.0.tar.gz", repos = NULL, type = "source")

library(PeruFoodComp)
```

Requisitos: R \>= 4.1.0 y dependencias estándar de CRAN (`dplyr`,
`tidyr`, `tibble`, `stringi`, `ggplot2`, `scales`, `viridisLite`,
`openxlsx`, `readxl`, `shiny`, `bslib`, `DT`, `plotly`, `rlang`).

------------------------------------------------------------------------

## 3. Conjuntos de Datos Incluidos / Bundled Datasets

1.  `tpca2023`: Base principal validada (`2,228` registros × `36`
    variables; `1,125` alimentos en Grupos `A`–`U` y `1,103` registros
    correspondientes a `567` preparaciones únicas en el Grupo `S`).
2.  `tpca_foods`: Catálogo ligero de los `1,125` alimentos individuales
    (`A`–`U`).
3.  `tpca_preparations`: Catálogo de las `567` preparaciones únicas del
    Grupo `S` con resumen de estratos socioeconómicos (`A`–`E`)
    disponibles.
4.  `tpca_groups`: Clasificación oficial de los `15` grupos (`A`–`U` y
    `S`), conteos verificados y páginas del PDF.
5.  `tpca_components`: Diccionario bilingüe de los `22` componentes
    nutricionales, unidades, decimales oficiales (Tabla 6) e
    identificadores FAO/INFOODS.
6.  `tpca_metadata`: Metadatos bibliográficos, ISBN, sumas SHA-256 y
    declaraciones de atribución.
7.  `tpca_atwater`: Factores específicos de conversión energética de
    Atwater (Tabla 4, pág. 8).
8.  `tpca_conversion`: Factores de conversión de nitrógeno a proteína
    (Tabla 5, pág. 8; Jones 1941) y equivalencias de energía y
    carotenoides (pág. 7).

**Interpretación de valores especiales (pág. 12 del PDF oficial):** -
`0` (`0`, `0.0`, `0.00`): Nutriente ausente o presente en trazas bajo el
límite de detección analítico. - `NA` (viñeta `•` en el PDF): Valor no
determinado o no reportado. **Nunca** se reemplaza por cero.

------------------------------------------------------------------------

## 4. Referencia Rápida de Funciones por Módulo / Function Reference by Module

### 4.1. Consulta y Exploración (`R/food_query.R`)

- `food_data(type, groups)`: Recupera `tpca2023` completo o filtrado por
  tipo y grupos.
- `food_search(query, type, groups, fuzzy, max_distance, limit)`:
  Búsqueda insensible a mayúsculas y tildes, con opción aproximada
  transparente.
- `food_get(code, stratum)`: Consulta directa por código TPCA (`"A 1"`,
  `"A1"`, `"SE 1"`) o `record_id` (`"SE1_A"`).
- `food_groups(include_preparations)`: Resumen de los 15 grupos
  alimentarios.
- `food_filter(..., constraints, type, groups)`: Filtrado nutricional
  flexible (ej. `food_filter(iron >= 8, protein >= 12)`).
- `food_preparations(subgroup, stratum, detail)`: Consulta del catálogo
  (`567`) o registros (`1,103`) del Grupo S (`SE`, `SS`, `SR`, `SB`,
  `SP`).
- `nutrient_info(nutrient, category)`: Metadatos FAO/INFOODS y métodos
  analíticos de los 22 nutrientes.
- `food_metadata(section)` y `food_citation(format)`: Metadatos
  verificados y citas en APA, Vancouver y BibTeX.

### 4.2. Cálculo Nutricional y Energético (`R/food_calculate.R`)

- `food_calculate(food, grams, basis, portion_g, nutrients)`:
  Escalamiento por `grams`, `100g`, `portion`, `100kcal` o `1000kcal`.
- `food_energy(food, grams, include_fiber, specific_factors)`: Contrasta
  la energía oficial reportada (`kcal` y `kJ`) frente a estimaciones por
  factores generales o específicos de Atwater.
- `food_macros(...)`, `food_micros(..., type)`,
  `food_density(..., per_kcal)`, `food_energy_distribution(...)`.

### 4.3. Comparación, Ranking y Similitud (`R/food_compare.R`)

- `food_compare(foods, nutrients, basis, format)`
- `food_rank(nutrient, n, groups, type, basis, decreasing, exclude_zero)`,
  `food_top(...)`, `food_bottom(...)`
- `food_ratio(numerator, denominator, food, groups, top_n)`
- `food_similar(food, nutrients, n, standardize, metric, same_group)` y
  `food_substitute(...)` *(la similitud matemática no implica
  equivalencia clínica o dietética)*.

### 4.4. Análisis de Recetas (`R/recipe_analysis.R`)

- `recipe_calculate(ingredients, grams, servings, final_weight_g, yield_factor, retention_factors, recipe_name)`:
  Calcula composición total, por porción, por 100 g finales,
  contribución por ingrediente y auditoría de nutrientes faltantes
  (`$missing_summary`).
- `recipe_serving(recipe, servings, serving_weight_g)`,
  `recipe_compare(..., basis)`,
  `recipe_contribution(recipe, nutrients, value_type)`.

### 4.5. Epidemiología Nutricional e Ingesta Dietaria (`R/dietary_intake.R`)

- `food_match(data, food_col, code_col, stratum_col, manual_map)`:
  Vinculación masiva y transparente de recordatorios de 24 horas
  (`R24h`), registros y encuestas sin selección silenciosa de ítems
  ambiguos.
- `intake_calculate(data, id_col, day_col, code_col, grams_col, meal_col, freq_col)`:
  Cálculo vectorizado de ingesta por ítem consumido (incluye soporte
  para frecuencia diaria en `FFQ`).
- `intake_summary(intake, by = c("person_day", "person", "meal", "sample"))`:
  Resumen de ingesta observada con alertas explícitas sobre nutrientes
  faltantes y diferenciación entre ingesta observada e ingesta usual.
- `intake_groups(...)`, `intake_sources(...)`, `intake_density(...)`,
  `intake_check(...)`, `intake_coverage(...)`.

### 4.6. Bioestadística Exploratoria y Visualización Científica (`R/food_stats.R`, `R/plots.R`)

- Estadística y multivariado (con control automático de
  colinealidad/redundancia): [`food_stats()`](reference/food_stats.md),
  [`food_percentiles()`](reference/food_percentiles.md),
  [`food_correlation()`](reference/food_correlation.md),
  [`food_pca()`](reference/food_pca.md),
  [`food_cluster()`](reference/food_cluster.md).
- Gráficos `ggplot2` listos para publicación con paletas accesibles para
  daltonismo y pie de fuente oficial:
  [`plot_food()`](reference/plot_food.md),
  [`plot_compare()`](reference/plot_compare.md),
  [`plot_rank()`](reference/plot_rank.md),
  [`plot_density()`](reference/plot_density.md),
  [`plot_heatmap()`](reference/plot_heatmap.md),
  [`plot_radar()`](reference/plot_radar.md),
  [`plot_correlation()`](reference/plot_correlation.md),
  [`plot_pca()`](reference/plot_pca.md),
  [`plot_groups()`](reference/plot_groups.md),
  [`plot_energy()`](reference/plot_energy.md),
  [`plot_sources()`](reference/plot_sources.md),
  [`plot_missing()`](reference/plot_missing.md),
  [`theme_tpca()`](reference/theme_tpca.md).

### 4.7. Calidad de Datos y Exportación con Atribución (`R/data_quality.R`)

- [`data_validate()`](reference/data_validate.md),
  [`data_missing()`](reference/data_missing.md),
  [`data_coverage()`](reference/data_coverage.md),
  [`data_duplicates()`](reference/data_duplicates.md),
  [`data_dictionary()`](reference/data_dictionary.md),
  [`data_check_energy()`](reference/data_check_energy.md).
- `data_export(data, path, format = c("auto", "xlsx", "csv", "rds"))`:
  Exporta adjuntando automáticamente hoja/archivo/atributo de créditos y
  diccionario bilingüe.

------------------------------------------------------------------------

## 5. Uso del Dashboard Interactivo `PeruFoodComp Explorer`

Ejecute en R:

``` r

library(PeruFoodComp)
run_dashboard(lang = "es") # o lang = "en"
```

La barra superior permite alternar en tiempo real entre **Español /
Inglés** y **Modo Claro / Oscuro**. Cada módulo incluye botones para
descargar tablas (`.xlsx`/`.csv` con atribución), figuras (`.png`,
`.svg`, `.pdf`) y el **código R reproducible** exacto del análisis
realizado.
