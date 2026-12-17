# Quantify Ingredient Contributions Within a Recipe

Extracts the absolute or percentage contribution of each ingredient to
the nutritional profile of a \`"tpca_recipe"\` object.

## Usage

``` r
recipe_contribution(
  recipe,
  nutrients = c("energy_kcal", "protein", "fat", "carbohydrate_total", "fiber",
    "calcium", "iron", "zinc", "vitamin_c"),
  value_type = c("percentage", "amount", "long")
)
```

## Arguments

- recipe:

  A \`"tpca_recipe"\` object from \[recipe_calculate()\].

- nutrients:

  Optional character vector of nutrients (defaults to key macro- and
  micronutrients).

- value_type:

  Either \`"percentage"\` (default, \` \`"amount"\` (absolute nutrient
  quantity contributed by the ingredient), or \`"long"\` (returns both
  \`amount\` and \`pct_contribution\` in tidy format).

## Value

A tibble of ingredient contributions.

## Examples

``` r
rec <- suppressWarnings(recipe_calculate(c("A 56", "F 29", "U 3"), c(80, 100, 120)))
recipe_contribution(rec, nutrients = c("energy_kcal", "protein", "iron"))
#> # A tibble: 3 × 8
#>   ingredient_order record_id food_code food_name_clean grams energy_kcal protein
#>              <int> <chr>     <chr>     <chr>           <dbl>       <dbl>   <dbl>
#> 1                1 A56       A 56      Quinua dulce, …    80        57.9   29.5 
#> 2                2 F29       F 29      Pollo, sangre …   100        18.5   62.9 
#> 3                3 U3        U 3       Camote amarill…   120        23.6    7.62
#> # ℹ 1 more variable: iron <dbl>
```
