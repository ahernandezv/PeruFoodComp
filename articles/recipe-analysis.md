# 4. Recipe and Food Preparation Analysis

## Methodological Principles for Recipe Calculation

[`recipe_calculate()`](../reference/recipe_calculate.md) computes
nutritional profiles from edible ingredient weights while separating
four distinct outputs:

1.  **Total recipe composition** (`$total`)
2.  **Per-serving composition** (`$per_serving`)
3.  **Composition per 100 g of final cooked product** (`$per_100g`)
4.  **Ingredient-level absolute and percentage contributions**
    (`$contributions`)

`PeruFoodComp` **never invents cooking yield or nutrient retention
factors**. Researchers may supply measured `final_weight_g` (or
`yield_factor`) and literature-validated `retention_factors`.
Furthermore, whenever any ingredient has an unreported (`NA`) nutrient
in TPCA 2023, [`recipe_calculate()`](../reference/recipe_calculate.md)
alerts the user and logs coverage in `$missing_summary`.

``` r

library(PeruFoodComp)

guiso_quinua <- recipe_calculate(
  ingredients = c("A 56", "F 29", "U 3", "B 1", "D 7"),
  grams = c(100, 120, 160, 80, 15),
  servings = 3,
  final_weight_g = 620,
  retention_factors = c(vitamin_c = 0.70, thiamin = 0.85),
  recipe_name = "Guiso andino de quinua con sangrecita"
)
#> Warning: Recipe 'Guiso andino de quinua con sangrecita' has unreported (`NA`)
#> ingredient values for 5 nutrient(s) (carbohydrate_available, fiber, sodium,
#> potassium, carotene_equivalents); totals reflect lower-bound sums of reported
#> ingredients. Inspect `$missing_summary`.

guiso_quinua
#> <tpca_recipe: Guiso andino de quinua con sangrecita>
#>   Ingredients: 5 | Raw weight: 475.0 g | Final weight: 620.0 g | Servings: 3 (206.7 g/serving)
#>   Key nutrients (Total / Per serving / Per 100 g final):
#> # A tibble: 3 × 9
#>   basis        weight_g energy_kcal protein   fat carbohydrate_total fiber  iron
#>   <chr>           <dbl>       <dbl>   <dbl> <dbl>              <dbl> <dbl> <dbl>
#> 1 total_recipe     620         747.   40.2  20.7               110.  12.5   79.9
#> 2 per_serving      207.        249.   13.4   6.91               36.5  4.15  26.6
#> 3 per_100g_fi…     100         120.    6.49  3.34               17.7  2.01  12.9
#> # ℹ 1 more variable: calcium <dbl>
#>   Source: Peruvian Food Composition Tables 2023 (INS/MINSA/CENAN) | Software: PeruFoodComp
```

## Inspecting Per-Serving Values, Ingredient Contributions, and Missingness

``` r

# Recalculate for 4 smaller child servings
recipe_serving(guiso_quinua, servings = 4)[, c("recipe_name", "servings", "weight_g", "energy_kcal", "protein", "iron", "vitamin_c")]
#> # A tibble: 1 × 7
#>   recipe_name              servings weight_g energy_kcal protein  iron vitamin_c
#>   <chr>                       <dbl>    <dbl>       <dbl>   <dbl> <dbl>     <dbl>
#> 1 Guiso andino de quinua …        4      155        187.    10.1  20.0      8.62

# Percentage contribution of each ingredient to key nutrients
recipe_contribution(guiso_quinua, nutrients = c("energy_kcal", "protein", "iron", "calcium", "vitamin_a"))
#> # A tibble: 5 × 10
#>   ingredient_order record_id food_code food_name_clean grams energy_kcal protein
#>              <int> <chr>     <chr>     <chr>           <dbl>       <dbl>   <dbl>
#> 1                1 A56       A 56      Quinua dulce, …   100       46.7    28.8 
#> 2                2 F29       F 29      Pollo, sangre …   120       14.3    59.0 
#> 3                3 U3        U 3       Camote amarill…   160       20.4     7.95
#> 4                4 B1        B 1       Acelga, hojas …    80        0.86    4.17
#> 5                5 D7        D 7       Aceite vegetal…    15       17.8     0   
#> # ℹ 3 more variables: calcium <dbl>, iron <dbl>, vitamin_a <dbl>

# Audit of missing nutrient determinations across recipe ingredients
guiso_quinua$missing_summary[guiso_quinua$missing_summary$n_ingredients_missing > 0, ]
#> # A tibble: 6 × 7
#>   nutrient      n_ingredients_total n_ingredients_reported n_ingredients_missing
#>   <chr>                       <int>                  <int>                 <int>
#> 1 carbohydrate…                   5                      4                     1
#> 2 fiber                           5                      4                     1
#> 3 sodium                          5                      3                     2
#> 4 potassium                       5                      3                     2
#> 5 carotene_equ…                   5                      2                     3
#> 6 folate                          5                      0                     5
#> # ℹ 3 more variables: pct_weight_covered <dbl>, all_missing <lgl>,
#> #   partial_missing <lgl>
```

## Side-by-Side Comparison of Alternative Recipe Formulations

``` r

arroz_pollo_casero <- suppressWarnings(recipe_calculate(
  ingredients = c("A 3", "F 83", "T 2", "B 1"),
  grams = c(120, 120, 80, 60),
  servings = 3,
  final_weight_g = 580,
  recipe_name = "Arroz con pollo y arvejas"
))

recipe_compare(
  guiso_quinua,
  arroz_pollo_casero,
  basis = "per_serving",
  nutrients = c("energy_kcal", "protein", "fat", "fiber", "iron", "zinc", "calcium")
)
#> # A tibble: 2 × 11
#>   recipe_name      basis servings weight_g energy_kcal protein   fat fiber  iron
#>   <chr>            <chr>    <dbl>    <dbl>       <dbl>   <dbl> <dbl> <dbl> <dbl>
#> 1 Guiso andino de… per_…        3     207.        249.    13.4  6.91  4.15 26.6 
#> 2 Arroz con pollo… per_…        3     193.        248.    19.4  2.74  1.84  3.98
#> # ℹ 2 more variables: zinc <dbl>, calcium <dbl>
```

*Data Source: Tablas Peruanas de Composición de Alimentos 2023
(INS/MINSA/CENAN).*
