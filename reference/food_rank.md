# Order Peruvian Foods by Nutrient Content or Nutrient Density

Ranks foods and/or preparations by a target nutritional component on a
per-100 g or isoenergetic (\`100kcal\`, \`1000kcal\`) basis, excluding
records where the target nutrient is unreported (\`NA\`).

## Usage

``` r
food_rank(
  nutrient,
  n = NULL,
  groups = NULL,
  type = c("food", "all", "preparation"),
  basis = c("100g", "100kcal", "1000kcal"),
  decreasing = TRUE,
  exclude_zero = FALSE
)
```

## Arguments

- nutrient:

  Single nutrient variable name (e.g., \`"iron"\`, \`"protein"\`,
  \`"vitamin_c"\`).

- n:

  Optional positive integer limiting the number of returned rows
  (\`NULL\` returns all ranked records).

- groups:

  Optional character vector of food group codes (\`"A"\`–\`"U"\`,
  \`"S"\`).

- type:

  Record type filter: \`"food"\` (default, Groups A–U), \`"all"\`, or
  \`"preparation"\`.

- basis:

  Ranking basis: \`"100g"\` (default), \`"100kcal"\`, or \`"1000kcal"\`.

- decreasing:

  Logical; \`TRUE\` (default) ranks highest-to-lowest, \`FALSE\`
  lowest-to-highest.

- exclude_zero:

  Logical; if \`TRUE\`, omits items with zero/trace (\`0\`) values
  (useful when ranking lowest non-zero sources). Default \`FALSE\`.

## Value

A tibble with \`rank\`, identifiers, \`basis\`, \`energy_kcal\`, and the
ranked nutrient value (\`value\` and original column).

## Examples

``` r
food_rank("iron", n = 10, type = "food")
#> # A tibble: 10 × 13
#>     rank record_id food_code food_name_clean  food_group_code food_group stratum
#>    <int> <chr>     <chr>     <chr>            <chr>           <chr>      <chr>  
#>  1     1 B121      B 121     Tomillo seco     B               Verduras,… NA     
#>  2     2 L22       L 22      Cushuro o nosto… L               Misceláne… NA     
#>  3     3 E2        E 2       Aska (crustáceo… E               Pescados … NA     
#>  4     4 E3        E 3       Aska, sometido … E               Pescados … NA     
#>  5     5 F109      F 109     Cerdo, sangre d… F               Carnes y … NA     
#>  6     6 F99       F 99      Res, sangre cru… F               Carnes y … NA     
#>  7     7 F98       F 98      Res, sangre coc… F               Carnes y … NA     
#>  8     8 F65       F 65      Carnero, sangre… F               Carnes y … NA     
#>  9     9 Q9        Q 9       Alimento instan… Q               Alimentos… NA     
#> 10    10 F29       F 29      Pollo, sangre d… F               Carnes y … NA     
#> # ℹ 6 more variables: basis <chr>, nutrient <chr>, unit <chr>, value <dbl>,
#> #   value_per_100g <dbl>, energy_kcal_per_100g <dbl>
food_rank("protein", n = 5, groups = "T", basis = "100kcal")
#> # A tibble: 5 × 13
#>    rank record_id food_code food_name_clean   food_group_code food_group stratum
#>   <int> <chr>     <chr>     <chr>             <chr>           <chr>      <chr>  
#> 1     1 T85       T 85      Proteínas, (prot… T               Leguminos… NA     
#> 2     2 T16       T 16      Frejol canario c… T               Leguminos… NA     
#> 3     3 T49       T 49      Habas secas sin … T               Leguminos… NA     
#> 4     4 T54       T 54      Lentejas grandes  T               Leguminos… NA     
#> 5     5 T38       T 38      Frejol tarhui o … T               Leguminos… NA     
#> # ℹ 6 more variables: basis <chr>, nutrient <chr>, unit <chr>, value <dbl>,
#> #   value_per_100g <dbl>, energy_kcal_per_100g <dbl>
```
