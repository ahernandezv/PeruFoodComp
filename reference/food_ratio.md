# Compute Ratios Between Pairs of Nutritional Components

Computes nutrient-to-nutrient ratios (e.g., \`potassium / sodium\`,
\`calcium / phosphorus\`, \`iron / energy_kcal\`) for selected foods or
across entire food groups. Zero or missing denominators yield
\`NA_real\_\`.

## Usage

``` r
food_ratio(
  numerator,
  denominator,
  food = NULL,
  groups = NULL,
  type = c("food", "all", "preparation"),
  top_n = NULL,
  stratum = NULL
)
```

## Arguments

- numerator:

  Single nutrient name for the numerator (e.g., \`"potassium"\`).

- denominator:

  Single nutrient name for the denominator (e.g., \`"sodium"\`).

- food:

  Optional character vector of TPCA codes, \`record_id\` keys, or exact
  food names. If \`NULL\` (default), computes the ratio across all
  records matching \`type\` and \`groups\`.

- groups:

  Optional character vector of food group codes when \`food = NULL\`.

- type:

  Record type when \`food = NULL\`: \`"food"\` (default), \`"all"\`, or
  \`"preparation"\`.

- top_n:

  Optional positive integer; if supplied, orders by descending finite
  ratio and returns the top \`top_n\` rows.

- stratum:

  Optional socioeconomic stratum (\`"A"\`–\`"E"\`) when \`food\` is
  supplied.

## Value

A tibble containing \`numerator\`, \`denominator\`, raw per-100 g
values, and \`ratio\`.

## Examples

``` r
food_ratio("calcium", "phosphorus", food = c("A 1", "A 56", "G 14"))
#> # A tibble: 3 × 9
#>   record_id food_code food_name_clean  food_group_code numerator numerator_value
#>   <chr>     <chr>     <chr>            <chr>           <chr>               <dbl>
#> 1 A1        A 1       Kiwicha, achita… A               calcium               236
#> 2 A56       A 56      Quinua dulce, b… A               calcium               115
#> 3 G14       G 14      Queso fresco de… G               calcium              1105
#> # ℹ 3 more variables: denominator <chr>, denominator_value <dbl>, ratio <dbl>
food_ratio("potassium", "sodium", groups = "U", top_n = 5)
#> # A tibble: 5 × 9
#>   record_id food_code food_name_clean  food_group_code numerator numerator_value
#>   <chr>     <chr>     <chr>            <chr>           <chr>               <dbl>
#> 1 U82       U 82      "Papa \"cóctel\… U               potassium             457
#> 2 U47       U 47      "Maca, harina d… U               potassium             609
#> 3 U85       U 85      "Papa morada si… U               potassium             306
#> 4 U53       U 53      "Papa canchan"   U               potassium             477
#> 5 U1        U 1       "Arracacha o ra… U               potassium             453
#> # ℹ 3 more variables: denominator <chr>, denominator_value <dbl>, ratio <dbl>
```
