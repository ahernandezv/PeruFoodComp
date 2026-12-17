
<!-- README.md is generated from README.Rmd. Please edit that file -->

# PeruFoodComp <img src="man/figures/logo.png" align="right" height="138" alt="PeruFoodComp hex logo" />

**Peruvian Food Composition Data and Analysis Tools**

`PeruFoodComp` provides standardized and documented food composition
data from the **2023 Peruvian Food Composition Tables** (*Tablas
Peruanas de Composición de Alimentos*, 11th digital edition, March 2025;
ISBN `978-612-310-178-7`), along with tools for accent-insensitive food
searching, multi-basis nutrient and energy calculation, multivariate
food comparison, recipe formulation, 24-hour recall and epidemiological
dietary intake estimation, publication-ready `ggplot2` visualizations,
data quality assessment, and interactive bilingual (`ES`/`EN`)
exploration via the **PeruFoodComp Explorer** Shiny dashboard.

------------------------------------------------------------------------

## Primary Data Attribution and Institutional Independence

- **Primary Data Source:** Reyes García, M. M., Gómez Sánchez Prieto, V.
  I., & Espinoza Barrientos, C. M. (2023). *Tablas peruanas de
  composición de alimentos* (11.ª ed. digital, marzo 2025). Lima:
  Ministerio de Salud del Perú (MINSA), Instituto Nacional de Salud
  (INS), Centro Nacional de Alimentación, Nutrición y Vida Saludable
  (CENAN). 187 p. ISBN `978-612-310-178-7`. Depósito Legal BNP
  `N.° 2025-02396`. Available free of charge at <https://www.gob.pe/ins>
  (*“La versión electrónica de este documento se encuentra disponible en
  forma gratuita en www.ins.gob.pe. Se autoriza su reproducción total o
  parcial, siempre y cuando se cite la fuente”*).
- **Software Implementation:** Developed and maintained by **Akram
  Hernández-Vásquez** (MIT License applies strictly to the R software
  code, algorithms, documentation, and dashboard; it is not assigned to
  the primary INS/MINSA dataset).
- **Institutional Independence Notice:** `PeruFoodComp` is an
  independent scientific software implementation. It does **not**
  constitute a new official food composition table and does **not**
  imply institutional endorsement by INS or MINSA.

------------------------------------------------------------------------

## Validated Database Scope (`tpca2023`)

Every single one of the **49,016 nutrient cells** (`2,228` records ×
`22` nutritional components) was reconciled against an independent
coordinate extraction of the official 187-page PDF (`0` cell
mismatches):

- **1,125 individual foods** across **14 food groups** (Groups `A`–`U`,
  per 100 g edible portion).
- **567 unique prepared dishes** expanding to **1,103 records** in
  **Group `S`** (*Alimentos preparados*: Entradas `SE`, Segundos `SS`,
  Refrescos `SR`, Bebidas para desayuno `SB`, Postres `SP`, stratified
  by ENCONUT socioeconomic strata `A`–`E` and 53 laboratory-analyzed
  preparations).
- **22 nutritional components** mapped to FAO/INFOODS identifiers
  (`energy_kcal`, `energy_kj`, `water`, `protein`, `fat`,
  `carbohydrate_total`, `carbohydrate_available`, `fiber`, `ash`,
  `calcium`, `phosphorus`, `zinc`, `iron`, `sodium`, `potassium`,
  `carotene_equivalents`, `vitamin_a`, `thiamin`, `riboflavin`,
  `niacin`, `vitamin_c`, `folate`).
- Strict preservation of official symbols: `0` = absent or trace below
  detection limit; `NA` (`•` in PDF) = unreported value (never replaced
  with zero).

------------------------------------------------------------------------

## Installation

``` r
# Install from CRAN (once accepted):
install.packages("PeruFoodComp")

# Or install the development version from GitHub:
# install.packages("remotes")
remotes::install_github("ahernandezv/PeruFoodComp")
```

------------------------------------------------------------------------

## Executed Examples (Using Validated Official Data)

``` r
library(PeruFoodComp)

# 1. Accent-insensitive search across Peruvian foods
food_search("kiwicha", groups = "A", limit = 4)[, c("food_code", "food_name_clean", "energy_kcal", "protein", "iron", "calcium")]
#> # A tibble: 4 × 6
#>   food_code food_name_clean                    energy_kcal protein  iron calcium
#>   <chr>     <chr>                                    <dbl>   <dbl> <dbl>   <dbl>
#> 1 A 97      Kiwicha, harina de                         352    12.2  5.3      214
#> 2 A 178     Kiwicha tostada, harina de                 364    13.2  5.62     115
#> 3 A 99      Kiwicha, precocida, hojuela de             400    13.4  7.21      NA
#> 4 A 1       Kiwicha, achita o achis o amaranto         351    12.8  7.32     236

# 2. Multi-basis nutrient calculation (75 g edible portion of cooked chicken blood, F 29)
food_calculate("F 29", grams = 75, nutrients = c("energy_kcal", "protein", "iron", "zinc"))
#> # A tibble: 1 × 13
#>   record_id food_code food_name_clean   food_group_code food_group stratum basis
#>   <chr>     <chr>     <chr>             <chr>           <chr>      <chr>   <chr>
#> 1 F29       F 29      Pollo, sangre de… F               Carnes y … <NA>    75 g 
#> # ℹ 6 more variables: reference_amount <dbl>, scaling_factor <dbl>,
#> #   energy_kcal <dbl>, protein <dbl>, iron <dbl>, zinc <dbl>

# 3. Contrast published table energy vs. Atwater conversion-factor estimates
food_energy(c("A 1", "A 56", "F 83", "U 3"), grams = 100)
#> # A tibble: 4 × 11
#>   record_id food_code food_name_clean            grams reported_kcal reported_kj
#>   <chr>     <chr>     <chr>                      <dbl>         <dbl>       <dbl>
#> 1 A1        A 1       Kiwicha, achita o achis o…   100           351        1469
#> 2 A56       A 56      Quinua dulce, blanca (Pun…   100           349        1459
#> 3 F83       F 83      Pollo, pechuga de, sin pi…   100           201         841
#> 4 U3        U 3       Camote amarillo sin cásca…   100            95         399
#> # ℹ 5 more variables: expected_kj_from_kcal <dbl>, atwater_general_kcal <dbl>,
#> #   atwater_general_kj <dbl>, carbohydrate_basis_used <chr>,
#> #   diff_reported_vs_atwater_kcal <dbl>
```

### Side-by-Side Comparison and Scientific Visualization

``` r
food_compare(
  foods = c("A 1", "A 56", "F 29", "T 2", "U 3"),
  nutrients = c("energy_kcal", "protein", "fiber", "calcium", "iron", "zinc")
)
#> # A tibble: 5 × 15
#>   record_id food_code food_name_clean   food_group_code food_group stratum basis
#>   <chr>     <chr>     <chr>             <chr>           <chr>      <chr>   <chr>
#> 1 A1        A 1       Kiwicha, achita … A               Cereales … <NA>    100 g
#> 2 A56       A 56      Quinua dulce, bl… A               Cereales … <NA>    100 g
#> 3 F29       F 29      Pollo, sangre de… F               Carnes y … <NA>    100 g
#> 4 T2        T 2       Arveja, fresca s… T               Leguminos… <NA>    100 g
#> 5 U3        U 3       Camote amarillo … U               Tubérculo… <NA>    100 g
#> # ℹ 8 more variables: reference_amount <dbl>, scaling_factor <dbl>,
#> #   energy_kcal <dbl>, protein <dbl>, fiber <dbl>, calcium <dbl>, iron <dbl>,
#> #   zinc <dbl>

plot_rank("iron", n = 10, type = "food")
```

<img src="man/figures/README-readme-rank-iron-1.png" alt="" width="100%" />

### Recipe Formulation (`recipe_calculate()`)

``` r
rec <- suppressWarnings(recipe_calculate(
  ingredients = c("A 56", "F 29", "U 3", "B 1"),
  grams = c(80, 100, 150, 60),
  servings = 2,
  final_weight_g = 450,
  recipe_name = "Guiso andino de quinua y sangrecita"
))
rec$summary[, c("basis", "weight_g", "energy_kcal", "protein", "fiber", "iron", "calcium")]
#> # A tibble: 3 × 7
#>   basis          weight_g energy_kcal protein fiber  iron calcium
#>   <chr>             <dbl>       <dbl>   <dbl> <dbl> <dbl>   <dbl>
#> 1 total_recipe        450        516.   33.3  10.5   65.5   224. 
#> 2 per_serving         225        258.   16.7   5.26  32.8   112. 
#> 3 per_100g_final      100        115.    7.41  2.34  14.6    49.7
```

### Nutritional Epidemiology & 24-Hour Dietary Recall Assessment

``` r
recall_df <- data.frame(
  participant_id = c("ID01", "ID01", "ID01", "ID02", "ID02"),
  day = c(1, 1, 2, 1, 1),
  meal = c("Desayuno", "Almuerzo", "Desayuno", "Desayuno", "Almuerzo"),
  food_code = c("A 1", "F 29", "A 56", "U 3", "T 2"),
  grams = c(60, 85, 70, 180, 130)
)

intk <- intake_calculate(recall_df, meal_col = "meal")
suppressWarnings(intake_summary(intk, by = "person_day")[, c("participant_id", "day", "total_grams", "energy_kcal", "protein", "iron", "zinc")])
#> # A tibble: 3 × 7
#>   participant_id   day total_grams energy_kcal protein  iron  zinc
#>   <chr>          <dbl>       <dbl>       <dbl>   <dbl> <dbl> <dbl>
#> 1 ID01               1         145        286.   24.5  48.6   2.21
#> 2 ID01               2          70        244.    8.12  3.71  2.31
#> 3 ID02               1         310        282.   12.8   2.98  2.33
intake_sources(intk, nutrient = "iron")[, c("rank", "record_id", "food_name_clean", "total_amount", "pct_contribution", "cumulative_pct")]
#> # A tibble: 5 × 6
#>    rank record_id food_name_clean   total_amount pct_contribution cumulative_pct
#>   <int> <chr>     <chr>                    <dbl>            <dbl>          <dbl>
#> 1     1 F29       Pollo, sangre de…       44.2              80.0            80.0
#> 2     2 A1        Kiwicha, achita …        4.39              7.94           87.9
#> 3     3 A56       Quinua dulce, bl…        3.71              6.71           94.6
#> 4     4 T2        Arveja, fresca s…        2.21              4              98.6
#> 5     5 U3        Camote amarillo …        0.774             1.4           100
```

------------------------------------------------------------------------

## Interactive Dashboard: PeruFoodComp Explorer

``` r
library(PeruFoodComp)
run_dashboard()
```

------------------------------------------------------------------------

## Guía Rápida en Español

- `food_search("aji charapita")` / `food_get("A 1")`: Búsqueda tolerante
  a tildes y consulta por código oficial TPCA.
- `food_calculate("A 56", grams = 80)`: Cálculo por gramaje consumido,
  porción, `100g`, `100kcal` o `1000kcal`.
- `recipe_calculate(...)`: Composición total, por porción, por 100 g
  finales y contribución porcentual de ingredientes.
- `food_match(...)` + `intake_calculate(...)` + `intake_summary(...)`:
  Vinculación transparente y estimación de ingesta observada para
  encuestas y recordatorios de 24 horas.
- `run_dashboard(lang = "es")`: Inicia el explorador interactivo
  bilingüe **PeruFoodComp Explorer**.
- Consulte la viñeta completa en español:
  `vignette("guia-rapida-es", package = "PeruFoodComp")`.

------------------------------------------------------------------------

## Citation

``` r
citation("PeruFoodComp")
#> To cite PeruFoodComp in publications, please cite BOTH the original
#> 2023 Peruvian Food Composition Tables (primary data source) and the
#> PeruFoodComp R package (software implementation):
#> 
#>   Reyes García, M. M., Gómez Sánchez Prieto, V. I., & Espinoza
#>   Barrientos, C. M. (2023). Tablas peruanas de composición de alimentos
#>   (11.ª ed. digital, marzo 2025). Lima: Ministerio de Salud, Instituto
#>   Nacional de Salud, Centro Nacional de Alimentación, Nutrición y Vida
#>   Saludable. ISBN 978-612-310-178-7. Disponible en
#>   https://www.ins.gob.pe
#> 
#>   Hernández-Vásquez, A. (2026). PeruFoodComp: Peruvian Food Composition
#>   Data and Analysis Tools. R package version 0.1.0.
#>   https://github.com/ahernandezv/PeruFoodComp
#> 
#> Note: PeruFoodComp is an independent scientific software implementation
#> and does not imply institutional endorsement by INS or MINSA.
#> 
#> To see these entries in BibTeX format, use 'print(<citation>,
#> bibtex=TRUE)', 'toBibtex(.)', or set
#> 'options(citation.bibtex.max=999)'.
```
