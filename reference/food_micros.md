# Extract Micronutrient Composition (Minerals and Vitamins)

Retrieves the 6 minerals (\`calcium\`, \`phosphorus\`, \`zinc\`,
\`iron\`, \`sodium\`, \`potassium\`) and/or 7 vitamins
(\`carotene_equivalents\`, \`vitamin_a\`, \`thiamin\`, \`riboflavin\`,
\`niacin\`, \`vitamin_c\`, \`folate\`) scaled to any weight, portion, or
isoenergetic basis.

## Usage

``` r
food_micros(
  food,
  grams = 100,
  basis = c("grams", "100g", "portion", "100kcal", "1000kcal"),
  portion_g = NULL,
  type = c("all", "minerals", "vitamins"),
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

- type:

  Micronutrient subset: \`"all"\` (default, 13 micronutrients),
  \`"minerals"\` (6 minerals), or \`"vitamins"\` (7 vitamins).

- stratum:

  Optional socioeconomic stratum (\`"A"\`–\`"E"\`) for Group S
  preparations.

## Value

A tibble with identifiers, basis metadata, and requested micronutrient
columns.

## Examples

``` r
food_micros(c("F 29", "A 1", "C 5"), type = "minerals")
#> # A tibble: 3 × 15
#>   record_id food_code food_name_clean   food_group_code food_group stratum basis
#>   <chr>     <chr>     <chr>             <chr>           <chr>      <chr>   <chr>
#> 1 F29       F 29      Pollo, sangre de… F               Carnes y … NA      100 g
#> 2 A1        A 1       Kiwicha, achita … A               Cereales … NA      100 g
#> 3 C5        C 5       Aguaje, pulpa de  C               Frutas y … NA      100 g
#> # ℹ 8 more variables: reference_amount <dbl>, scaling_factor <dbl>,
#> #   calcium <dbl>, phosphorus <dbl>, zinc <dbl>, iron <dbl>, sodium <dbl>,
#> #   potassium <dbl>
food_micros("C 5", grams = 80, type = "vitamins")
#> # A tibble: 1 × 16
#>   record_id food_code food_name_clean  food_group_code food_group  stratum basis
#>   <chr>     <chr>     <chr>            <chr>           <chr>       <chr>   <chr>
#> 1 C5        C 5       Aguaje, pulpa de C               Frutas y d… NA      80 g 
#> # ℹ 9 more variables: reference_amount <dbl>, scaling_factor <dbl>,
#> #   carotene_equivalents <dbl>, vitamin_a <dbl>, thiamin <dbl>,
#> #   riboflavin <dbl>, niacin <dbl>, vitamin_c <dbl>, folate <dbl>
```
