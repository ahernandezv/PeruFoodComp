# Compare Nutritional Profiles Across Peruvian Foods

Compares two or more foods or preparations side-by-side on a weight
(\`100g\`, \`grams\`) or isoenergetic (\`100kcal\`, \`1000kcal\`) basis,
returning either a wide comparison table or a tidy long table with
units.

## Usage

``` r
food_compare(
  foods,
  nutrients = NULL,
  basis = c("100g", "grams", "100kcal", "1000kcal"),
  grams = 100,
  format = c("wide", "long"),
  stratum = NULL
)
```

## Arguments

- foods:

  Character vector of at least 2 TPCA codes, \`record_id\` keys, or
  exact Spanish food names (or a TPCA tibble).

- nutrients:

  Optional character vector of nutrients to compare (defaults to key
  macro- and micronutrients when \`NULL\`).

- basis:

  Comparison basis: \`"100g"\` (default), \`"grams"\`, \`"100kcal"\`, or
  \`"1000kcal"\`.

- grams:

  Edible quantity in grams when \`basis = "grams"\` (default \`100\`).

- format:

  Output layout: \`"wide"\` (default, one row per food) or \`"long"\`
  (tidy format with \`nutrient\`, \`spanish_name\`, \`unit\`, and
  \`value\`).

- stratum:

  Optional socioeconomic stratum (\`"A"\`–\`"E"\`) for Group S.

## Value

A tibble comparing the selected foods.

## Examples

``` r
food_compare(c("A 1", "A 56", "A 3"), nutrients = c("energy_kcal", "protein", "fiber", "iron"))
#> # A tibble: 3 × 13
#>   record_id food_code food_name_clean   food_group_code food_group stratum basis
#>   <chr>     <chr>     <chr>             <chr>           <chr>      <chr>   <chr>
#> 1 A1        A 1       Kiwicha, achita … A               Cereales … NA      100 g
#> 2 A56       A 56      Quinua dulce, bl… A               Cereales … NA      100 g
#> 3 A3        A 3       Arroz blanco cor… A               Cereales … NA      100 g
#> # ℹ 6 more variables: reference_amount <dbl>, scaling_factor <dbl>,
#> #   energy_kcal <dbl>, protein <dbl>, fiber <dbl>, iron <dbl>
food_compare(c("F 29", "F 83"), basis = "100kcal",
             nutrients = c("protein", "iron", "zinc"), format = "long")
#> # A tibble: 6 × 14
#>   record_id food_code food_name_clean   food_group_code food_group stratum basis
#>   <chr>     <chr>     <chr>             <chr>           <chr>      <chr>   <chr>
#> 1 F29       F 29      Pollo, sangre de… F               Carnes y … NA      100 …
#> 2 F29       F 29      Pollo, sangre de… F               Carnes y … NA      100 …
#> 3 F29       F 29      Pollo, sangre de… F               Carnes y … NA      100 …
#> 4 F83       F 83      Pollo, pechuga d… F               Carnes y … NA      100 …
#> 5 F83       F 83      Pollo, pechuga d… F               Carnes y … NA      100 …
#> 6 F83       F 83      Pollo, pechuga d… F               Carnes y … NA      100 …
#> # ℹ 7 more variables: reference_amount <dbl>, scaling_factor <dbl>,
#> #   nutrient <chr>, value <dbl>, spanish_name <chr>, english_name <chr>,
#> #   unit <chr>
```
