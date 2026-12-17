# Extract or Recalculate Per-Serving Recipe Composition

Returns the nutritional composition per serving from a \`"tpca_recipe"\`
object created by \[recipe_calculate()\], optionally updating the number
of servings or target serving weight in grams.

## Usage

``` r
recipe_serving(recipe, servings = NULL, serving_weight_g = NULL)
```

## Arguments

- recipe:

  A \`"tpca_recipe"\` object from \[recipe_calculate()\].

- servings:

  Optional positive number of servings overriding
  \`recipe\$metadata\$servings\`.

- serving_weight_g:

  Optional positive serving size in grams (overrides \`servings\` by
  scaling \`recipe\$per_100g\` by \`serving_weight_g / 100\`).

## Value

A 1-row tibble of per-serving nutritional values.

## Examples

``` r
rec <- suppressWarnings(recipe_calculate(c("A 56", "F 29"), grams = c(80, 100), servings = 2))
recipe_serving(rec, servings = 3)[, 1:10]
#> # A tibble: 1 × 10
#>   recipe_name  basis servings weight_g energy_kcal energy_kj water protein   fat
#>   <chr>        <chr>    <dbl>    <dbl>       <dbl>     <dbl> <dbl>   <dbl> <dbl>
#> 1 Custom Reci… per_…        3       60        123.      513.  29.3    9.69  1.51
#> # ℹ 1 more variable: carbohydrate_total <dbl>
```
