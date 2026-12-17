# Calculate Nutritional Composition of a Multi-Ingredient Recipe

Computes the complete nutritional profile of a recipe from its edible
ingredient quantities, clearly differentiating between: 1. \*\*Total
recipe composition\*\* (\`\$total\`), 2. \*\*Composition per serving\*\*
(\`\$per_serving\`), 3. \*\*Composition per 100 g of final
preparation\*\* (\`\$per_100g\`), and 4. \*\*Absolute and percentage
contribution of each ingredient\*\* (\`\$contributions\`).

Does \*\*not\*\* invent cooking yield or nutrient retention factors;
users may optionally supply \`final_weight_g\`, \`yield_factor\`, and/or
\`retention_factors\`. Missing nutrient values (\`NA\`) are tracked per
ingredient and explicitly warned rather than silently treated as
complete zero contributions.

## Usage

``` r
recipe_calculate(
  ingredients,
  grams = NULL,
  servings = 1,
  final_weight_g = NULL,
  yield_factor = NULL,
  retention_factors = NULL,
  recipe_name = "Custom Recipe",
  stratum_strategy = c("error", "mean")
)
```

## Arguments

- ingredients:

  Either: - A character vector of TPCA codes (\`"A 1"\`), \`record_id\`
  keys, or exact Spanish food names (paired with \`grams\`), OR - A data
  frame containing a food identifier column (\`food\`, \`food_code\`,
  \`record_id\`, or \`food_name\`), an edible quantity column
  (\`grams\`), and an optional \`stratum\` column.

- grams:

  Numeric vector of positive edible weights in grams (required when
  \`ingredients\` is a character vector; ignored if \`ingredients\` is a
  data frame with a \`grams\` column).

- servings:

  Positive numeric number of servings (default \`1\`).

- final_weight_g:

  Optional positive numeric final cooked weight of the preparation in
  grams (accounting for water evaporation or absorption). If \`NULL\`
  and \`yield_factor\` is \`NULL\`, \`per_100g\` uses the raw edible sum
  \`sum(grams)\` and records this assumption in \`\$metadata\`.

- yield_factor:

  Optional positive numeric cooking weight yield factor (\`final_weight
  = sum(grams) \* yield_factor\`), ignored if \`final_weight_g\` is
  provided directly.

- retention_factors:

  Optional named numeric vector of nutrient retention factors in \`(0,
  1\]\` (e.g., \`c(vitamin_c = 0.70, thiamin = 0.80, folate = 0.65)\`).
  Defaults to \`1.0\` (no unverified retention factor assumed).

- recipe_name:

  Character label for the recipe (default \`"Custom Recipe"\`).

- stratum_strategy:

  Strategy when a multi-stratum Group S code is used without an explicit
  stratum: \`"error"\` (default, requires explicit stratum) or
  \`"mean"\` (averages strata with a warning).

## Value

An S3 object of class \`"tpca_recipe"\` containing: - \`summary\`:
Multi-row tibble comparing \`total\`, \`per_serving\`, and
\`per_100g_final\` side-by-side. - \`total\`: 1-row tibble of total
recipe nutrients. - \`per_serving\`: 1-row tibble per serving. -
\`per_100g\`: 1-row tibble per 100 g of final preparation. -
\`ingredients\`: Resolved ingredient nutrient matrix. -
\`contributions\`: Long tibble of ingredient absolute and \` -
\`missing_summary\`: Per-nutrient missingness audit across
ingredients. - \`metadata\`: List of weights, yield/retention
assumptions, limitations, and TPCA 2023 source attribution.

## References

Reyes Garcia et al. (2023). \*Tablas peruanas de composicion de
alimentos\*. INS/MINSA/CENAN.

## Examples

``` r
rec <- recipe_calculate(
  ingredients = c("A 56", "F 29", "U 3", "B 1"),
  grams = c(80, 100, 150, 60),
  servings = 2,
  final_weight_g = 450,
  recipe_name = "Guiso andino de quinua y sangrecita"
)
#> Warning: Recipe 'Guiso andino de quinua y sangrecita' has unreported (`NA`) ingredient values for 5 nutrient(s) (carbohydrate_available, fiber, sodium, potassium, carotene_equivalents); totals reflect lower-bound sums of reported ingredients. Inspect `$missing_summary`.
rec$summary[, c("basis", "weight_g", "energy_kcal", "protein", "iron", "vitamin_c")]
#> # A tibble: 3 × 6
#>   basis          weight_g energy_kcal protein  iron vitamin_c
#>   <chr>             <dbl>       <dbl>   <dbl> <dbl>     <dbl>
#> 1 total_recipe        450        516.   33.3   65.5     44.1 
#> 2 per_serving         225        258.   16.7   32.8     22.1 
#> 3 per_100g_final      100        115.    7.41  14.6      9.81
```
