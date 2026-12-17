# Identify Peruvian Foods with the Lowest Content of a Nutrient

Convenience wrapper around \[food_rank()\] returning the bottom \`n\`
foods or preparations with the lowest content (or energy density) of
\`nutrient\`.

## Usage

``` r
food_bottom(
  nutrient,
  n = 10,
  groups = NULL,
  type = c("food", "all", "preparation"),
  basis = c("100g", "100kcal", "1000kcal"),
  exclude_zero = FALSE
)
```

## Arguments

- nutrient:

  Single nutrient variable name (e.g., \`"iron"\`, \`"protein"\`,
  \`"vitamin_c"\`).

- n:

  Number of lowest records to return (default \`10\`).

- groups:

  Optional character vector of food group codes (\`"A"\`–\`"U"\`,
  \`"S"\`).

- type:

  Record type filter: \`"food"\` (default, Groups A–U), \`"all"\`, or
  \`"preparation"\`.

- basis:

  Ranking basis: \`"100g"\` (default), \`"100kcal"\`, or \`"1000kcal"\`.

- exclude_zero:

  Logical; if \`TRUE\`, omits items with zero/trace (\`0\`) values
  (useful when ranking lowest non-zero sources). Default \`FALSE\`.

## Value

A ranked tibble of lowest-content records.

## Examples

``` r
food_bottom("sodium", n = 10, groups = "F", exclude_zero = TRUE)
#> # A tibble: 10 × 13
#>     rank record_id food_code food_name_clean  food_group_code food_group stratum
#>    <int> <chr>     <chr>     <chr>            <chr>           <chr>      <chr>  
#>  1     1 F108      F 108     Cerdo, pulpa de… F               Carnes y … NA     
#>  2     2 F82       F 82      Pollo, pechuga … F               Carnes y … NA     
#>  3     3 F105      F 105     Carnero, pulpa … F               Carnes y … NA     
#>  4     4 F80       F 80      Pollo, molleja … F               Carnes y … NA     
#>  5     5 F94       F 94      Res, hígado de,… F               Carnes y … NA     
#>  6     6 F107      F 107     Cerdo, chuleta … F               Carnes y … NA     
#>  7     7 F113      F 113     Gallina, pierna… F               Carnes y … NA     
#>  8     8 F111      F 111     Cuy, pecho de, … F               Carnes y … NA     
#>  9     9 F66       F 66      Cerdo, carne ma… F               Carnes y … NA     
#> 10    10 F112      F 112     Cuy, pierna de,… F               Carnes y … NA     
#> # ℹ 6 more variables: basis <chr>, nutrient <chr>, unit <chr>, value <dbl>,
#> #   value_per_100g <dbl>, energy_kcal_per_100g <dbl>
```
