# Compare Nutritional Profiles Across Multiple Recipes

Compares two or more \`"tpca_recipe"\` objects side-by-side on a
\`"per_serving"\`, \`"per_100g"\`, or \`"total"\` basis.

## Usage

``` r
recipe_compare(
  ...,
  basis = c("per_serving", "per_100g", "total"),
  nutrients = NULL
)
```

## Arguments

- ...:

  Two or more \`"tpca_recipe"\` objects (or a single list of
  \`"tpca_recipe"\` objects).

- basis:

  Comparison basis: \`"per_serving"\` (default), \`"per_100g"\`, or
  \`"total"\`.

- nutrients:

  Optional character vector of nutrients to include (all 22 by default).

## Value

A tibble with one row per recipe on the requested basis.

## Examples

``` r
r1 <- suppressWarnings(recipe_calculate(c("A 56", "F 29"), c(80, 80),
                                        servings = 2, recipe_name = "Quinua con sangrecita"))
r2 <- suppressWarnings(recipe_calculate(c("A 3", "F 83"), c(80, 80),
                                        servings = 2, recipe_name = "Arroz con pollo"))
recipe_compare(r1, r2, nutrients = c("energy_kcal", "protein", "iron", "zinc"))
#> # A tibble: 2 × 8
#>   recipe_name           basis servings weight_g energy_kcal protein   iron  zinc
#>   <chr>                 <chr>    <dbl>    <dbl>       <dbl>   <dbl>  <dbl> <dbl>
#> 1 Quinua con sangrecita per_…        2       80        175.    12.6 22.9   1.60 
#> 2 Arroz con pollo       per_…        2       80        224.    17.1  0.644 0.972
```
