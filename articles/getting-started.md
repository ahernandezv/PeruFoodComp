# 1. Getting Started with PeruFoodComp

## Overview and Primary Data Attribution

`PeruFoodComp` provides standardized, cell-by-cell audited food
composition data and analytical tools for the **2023 Peruvian Food
Composition Tables** (*Tablas Peruanas de Composición de Alimentos*,
11th digital edition, March 2025; ISBN `978-612-310-178-7`), authored by
María Mercedes Reyes García, Víctor Iván Gómez Sánchez Prieto, and
Cecilia Mirtha Espinoza Barrientos at the Centro Nacional de
Alimentación, Nutrición y Vida Saludable (CENAN), Instituto Nacional de
Salud (INS), Ministerio de Salud del Perú (MINSA).

> **Attribution & Institutional Independence:** `PeruFoodComp` is an
> independent scientific software implementation developed by Akram
> Hernández-Vásquez. Authorship of the primary nutritional data belongs
> exclusively to the original INS/MINSA/CENAN authors. Always cite both
> the primary data source and the software package:

``` r

library(PeruFoodComp)

food_citation("both")
#> PRIMARY DATA SOURCE (TPCA 2023 - INS/MINSA/CENAN):
#>   Reyes García, M. M., Gómez Sánchez Prieto, V. I., & Espinoza Barrientos, C. M. (2023). Tablas peruanas de composición de alimentos (11.ª ed. digital, marzo 2025). Ministerio de Salud, Instituto Nacional de Salud, Centro Nacional de Alimentación, Nutrición y Vida Saludable. ISBN 978-612-310-178-7.
#> 
#> SOFTWARE IMPLEMENTATION (R Package & PeruFoodComp Explorer):
#>   Hernández-Vásquez, A. (2026). PeruFoodComp: Peruvian Food Composition Data and Analysis Tools. R package version 0.1.0.
#> 
#> INDEPENDENCE NOTICE: PeruFoodComp is an independent scientific software implementation. It does not constitute a new official food composition table nor imply institutional endorsement by the Instituto Nacional de Salud (INS) or Ministerio de Salud del Perú (MINSA).
```

## Core Datasets Included in `PeruFoodComp`

The package distributes eight validated, cross-referenced R objects:

| Object | Description | Dimensions |
|----|----|----|
| `tpca2023` | Complete validated composition table (1,125 foods + 1,103 preparation records) | 2,228 rows x 36 cols |
| `tpca_foods` | Catalog of individual Peruvian foods (Groups A–U) | 1,125 rows x 13 cols |
| `tpca_preparations` | Catalog of unique prepared dishes (Group S) | 567 rows x 13 cols |
| `tpca_groups` | Official classification of the 15 food/preparation groups | 15 rows x 12 cols |
| `tpca_components` | Bilingual dictionary of the 22 nutritional components & FAO/INFOODS tags | 22 rows x 23 cols |
| `tpca_metadata` | Verified bibliographic, ISBN, checksum, and attribution metadata | Named list (17 items) |
| `tpca_atwater` | Specific Atwater energy conversion factors (TPCA Table 4, p. 8) | 27 rows x 11 cols |
| `tpca_conversion` | Kjeldahl nitrogen-to-protein (Table 5) and nutritional conversion factors | 21 rows x 9 cols |

## Quick Workflow Example

### 1. Accent-Insensitive Food Search and Code Lookup

``` r

# Search native Andean grains without worrying about accents or capitalization
food_search("kiwicha", groups = "A", limit = 5)[, c("food_code", "food_name_clean", "energy_kcal", "protein", "iron")]
#> # A tibble: 5 × 5
#>   food_code food_name_clean                          energy_kcal protein  iron
#>   <chr>     <chr>                                          <dbl>   <dbl> <dbl>
#> 1 A 97      Kiwicha, harina de                               352    12.2  5.3 
#> 2 A 178     Kiwicha tostada, harina de                       364    13.2  5.62
#> 3 A 99      Kiwicha, precocida, hojuela de                   400    13.4  7.21
#> 4 A 1       Kiwicha, achita o achis o amaranto               351    12.8  7.32
#> 5 A 177     Kiwicha pop de Lima (listo para consumo)         410    14    5.59

# Retrieve exact records by official TPCA code
food_get(c("A 1", "A 56", "F 29"))[, c("food_code", "food_name_clean", "energy_kcal", "protein", "iron", "calcium")]
#> # A tibble: 3 × 6
#>   food_code food_name_clean                    energy_kcal protein  iron calcium
#>   <chr>     <chr>                                    <dbl>   <dbl> <dbl>   <dbl>
#> 1 A 1       Kiwicha, achita o achis o amaranto         351    12.8  7.32     236
#> 2 A 56      Quinua dulce, blanca (Puno)                349    11.6  5.3      115
#> 3 F 29      Pollo, sangre de, sancochada sin …          89    19.8 52         16
```

### 2. Calculate Nutrients for an Edible Portion

``` r

# Nutrients contributed by 75 g of cooked chicken blood ("sangrecita", F 29)
food_calculate("F 29", grams = 75, nutrients = c("energy_kcal", "protein", "iron", "zinc"))
#> # A tibble: 1 × 13
#>   record_id food_code food_name_clean   food_group_code food_group stratum basis
#>   <chr>     <chr>     <chr>             <chr>           <chr>      <chr>   <chr>
#> 1 F29       F 29      Pollo, sangre de… F               Carnes y … NA      75 g 
#> # ℹ 6 more variables: reference_amount <dbl>, scaling_factor <dbl>,
#> #   energy_kcal <dbl>, protein <dbl>, iron <dbl>, zinc <dbl>
```

### 3. Compare Foods on Weight or Isoenergetic Basis

``` r

food_compare(
  foods = c("A 1", "A 56", "A 3"),
  nutrients = c("energy_kcal", "protein", "fiber", "iron", "calcium"),
  basis = "100g"
)
#> # A tibble: 3 × 14
#>   record_id food_code food_name_clean   food_group_code food_group stratum basis
#>   <chr>     <chr>     <chr>             <chr>           <chr>      <chr>   <chr>
#> 1 A1        A 1       Kiwicha, achita … A               Cereales … NA      100 g
#> 2 A56       A 56      Quinua dulce, bl… A               Cereales … NA      100 g
#> 3 A3        A 3       Arroz blanco cor… A               Cereales … NA      100 g
#> # ℹ 7 more variables: reference_amount <dbl>, scaling_factor <dbl>,
#> #   energy_kcal <dbl>, protein <dbl>, fiber <dbl>, iron <dbl>, calcium <dbl>
```

### 4. Launch the Interactive Dashboard

``` r

run_dashboard()
```
