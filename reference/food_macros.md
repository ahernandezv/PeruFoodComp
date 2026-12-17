# Extract Macronutrient and Proximate Composition

Retrieves energy and the 7 macronutrient/proximate components
(\`water\`, \`protein\`, \`fat\`, \`carbohydrate_total\`,
\`carbohydrate_available\`, \`fiber\`, \`ash\`) scaled to any weight,
portion, or isoenergetic basis.

## Usage

``` r
food_macros(
  food,
  grams = 100,
  basis = c("grams", "100g", "portion", "100kcal", "1000kcal"),
  portion_g = NULL,
  stratum = NULL
)
```

## Arguments

- food:

  Character vector of TPCA codes (e.g., \`"A 1"\`, \`"F 29"\`),
  \`record_id\` keys (\`"SE1_A"\`), exact Spanish food names, or a
  tibble subset of \[tpca2023\].

- grams:

  Numeric vector of edible weights in grams (recycled if length 1). Used
  when \`basis = "grams"\` (default \`100\`). Must be non-negative
  (\`\>= 0\`).

- basis:

  Calculation basis: \`"grams"\` (default, scales by \`grams / 100\`),
  \`"100g"\` (fixes reference at 100 g), \`"portion"\` (scales by
  \`portion_g / 100\`), \`"100kcal"\` (nutrient density per 100 kcal
  reported), or \`"1000kcal"\` (nutrient density per 1,000 kcal
  reported).

- portion_g:

  Numeric portion size in grams (required when \`basis = "portion"\`,
  must be \`\> 0\`).

- stratum:

  Optional socioeconomic stratum (\`"A"\`–\`"E"\`) for Group S
  preparations.

## Value

A tibble with identifiers, basis metadata, \`energy_kcal\`, and the 7
macronutrient/proximate columns.

## Examples

``` r
food_macros(c("A 1", "T 1", "U 3"), grams = 150)
#> # A tibble: 3 × 17
#>   record_id food_code food_name_clean   food_group_code food_group stratum basis
#>   <chr>     <chr>     <chr>             <chr>           <chr>      <chr>   <chr>
#> 1 A1        A 1       Kiwicha, achita … A               Cereales … NA      150 g
#> 2 T1        T 1       Arveja partida, … T               Leguminos… NA      150 g
#> 3 U3        U 3       Camote amarillo … U               Tubérculo… NA      150 g
#> # ℹ 10 more variables: reference_amount <dbl>, scaling_factor <dbl>,
#> #   energy_kcal <dbl>, water <dbl>, protein <dbl>, fat <dbl>,
#> #   carbohydrate_total <dbl>, carbohydrate_available <dbl>, fiber <dbl>,
#> #   ash <dbl>
```
