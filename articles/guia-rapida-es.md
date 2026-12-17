# Guía Rápida en Español: PeruFoodComp

## Introducción y Reconocimiento de Autoría

`PeruFoodComp` es un paquete científico de R y aplicación interactiva
Shiny (**PeruFoodComp Explorer**) que implementa de forma estandarizada,
auditada y reproducible las **Tablas Peruanas de Composición de
Alimentos 2023** (11.ª edición digital, marzo 2025; ISBN
`978-612-310-178-7`), elaboradas por María Mercedes Reyes García, Víctor
Iván Gómez Sánchez Prieto y Cecilia Mirtha Espinoza Barrientos en el
Centro Nacional de Alimentación, Nutrición y Vida Saludable (CENAN),
Instituto Nacional de Salud (INS), Ministerio de Salud del Perú (MINSA).

> **Nota importante:** `PeruFoodComp` es un desarrollo informático
> independiente de Akram Hernández-Vásquez y no implica respaldo
> institucional del INS ni del MINSA. Al utilizar este paquete en
> investigaciones o reportes, cite siempre tanto la fuente oficial de
> los datos como el paquete de software:

``` r

library(PeruFoodComp)
food_citation("apa")
#> Reyes García, M. M., Gómez Sánchez Prieto, V. I., & Espinoza Barrientos, C. M. (2023). Tablas peruanas de composición de alimentos (11.ª ed. digital, marzo 2025). Ministerio de Salud, Instituto Nacional de Salud, Centro Nacional de Alimentación, Nutrición y Vida Saludable. ISBN 978-612-310-178-7.
```

## 1. Búsqueda y Consulta de Alimentos Peruanos

La búsqueda reconoce automáticamente diferencias de mayúsculas,
minúsculas y tildes:

``` r

# Buscar alimentos sin necesidad de escribir tildes
food_search("camote amarillo")[, c("food_code", "food_name_clean", "energy_kcal", "carbohydrate_total", "vitamin_a")]
#> # A tibble: 1 × 5
#>   food_code food_name_clean             energy_kcal carbohydrate_total vitamin_a
#>   <chr>     <chr>                             <dbl>              <dbl>     <dbl>
#> 1 U 3       Camote amarillo sin cáscara          95               23.4       517

# Consultar alimentos por código oficial TPCA (con o sin espacio)
food_get(c("A 1", "A56", "F29", "U54"))[, c("food_code", "food_name_clean", "energy_kcal", "protein", "iron")]
#> # A tibble: 4 × 5
#>   food_code food_name_clean                      energy_kcal protein  iron
#>   <chr>     <chr>                                      <dbl>   <dbl> <dbl>
#> 1 A 1       Kiwicha, achita o achis o amaranto           351    12.8  7.32
#> 2 A 56      Quinua dulce, blanca (Puno)                  349    11.6  5.3 
#> 3 F 29      Pollo, sangre de, sancochada sin sal          89    19.8 52   
#> 4 U 54      Papa, chuño negro, harina de                 322     5.8 23.0
```

## 2. Cálculo Nutricional por Gramaje y Densidad Energética

``` r

# Aporte nutricional de 85 g de sangrecita de pollo sancochada (F 29)
food_calculate("F 29", grams = 85, nutrients = c("energy_kcal", "protein", "iron", "zinc"))
#> # A tibble: 1 × 13
#>   record_id food_code food_name_clean   food_group_code food_group stratum basis
#>   <chr>     <chr>     <chr>             <chr>           <chr>      <chr>   <chr>
#> 1 F29       F 29      Pollo, sangre de… F               Carnes y … NA      85 g 
#> # ℹ 6 more variables: reference_amount <dbl>, scaling_factor <dbl>,
#> #   energy_kcal <dbl>, protein <dbl>, iron <dbl>, zinc <dbl>

# Distribución porcentual de macronutrientes
food_energy_distribution(c("A 1", "A 56", "T 2", "G 14"))
#> # A tibble: 4 × 14
#>   record_id food_code food_name_clean   reported_energy_kcal atwater_energy_kcal
#>   <chr>     <chr>     <chr>                            <dbl>               <dbl>
#> 1 A1        A 1       Kiwicha, achita …                  351               368. 
#> 2 A56       A 56      Quinua dulce, bl…                  349               358. 
#> 3 T2        T 2       Arveja, fresca s…                   85                98.8
#> 4 G14       G 14      Queso fresco de …                  265               265  
#> # ℹ 9 more variables: protein_kcal <dbl>, fat_kcal <dbl>,
#> #   carbohydrate_kcal <dbl>, fiber_kcal <dbl>, pct_protein <dbl>,
#> #   pct_fat <dbl>, pct_carbohydrate <dbl>, pct_fiber <dbl>,
#> #   carbohydrate_basis <chr>
```

## 3. Cálculo de Recetas

``` r

receta <- suppressWarnings(recipe_calculate(
  ingredients = c("A 56", "F 29", "U 3", "B 1"),
  grams = c(80, 100, 150, 60),
  servings = 2,
  final_weight_g = 450,
  recipe_name = "Guiso de quinua y sangrecita"
))
receta$summary[, c("basis", "weight_g", "energy_kcal", "protein", "iron", "calcium")]
#> # A tibble: 3 × 6
#>   basis          weight_g energy_kcal protein  iron calcium
#>   <chr>             <dbl>       <dbl>   <dbl> <dbl>   <dbl>
#> 1 total_recipe        450        516.   33.3   65.5   224. 
#> 2 per_serving         225        258.   16.7   32.8   112. 
#> 3 per_100g_final      100        115.    7.41  14.6    49.7
```

## 4. Evaluación de Ingesta Alimentaria (Recordatorio de 24 Horas)

``` r

r24h <- data.frame(
  participant_id = c("S01", "S01", "S02", "S02"),
  day = c(1, 1, 1, 1),
  food_code = c("A 1", "F 29", "A 56", "U 3"),
  grams = c(60, 90, 75, 180)
)
ingesta <- intake_calculate(r24h)
suppressWarnings(intake_summary(ingesta, by = "person_day")[, c("participant_id", "day", "total_grams", "energy_kcal", "protein", "iron")])
#> # A tibble: 2 × 6
#>   participant_id   day total_grams energy_kcal protein  iron
#>   <chr>          <dbl>       <dbl>       <dbl>   <dbl> <dbl>
#> 1 S01                1         150        291.    25.5 51.2 
#> 2 S02                1         255        433.    12.3  4.75
```

## 5. Visualización Científica y Dashboard Interactivo

``` r

plot_rank("iron", n = 10, type = "food", lang = "es")
```

![](guia-rapida-es_files/figure-html/unnamed-chunk-7-1.png)

Para abrir el explorador interactivo bilingüe **PeruFoodComp Explorer**:

``` r

run_dashboard(lang = "es")
```
