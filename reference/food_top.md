# Identify Peruvian Foods with the Highest Content of a Nutrient

Convenience wrapper around \[food_rank()\] returning the top \`n\` foods
or preparations with the highest content (or energy density) of
\`nutrient\`.

## Usage

``` r
food_top(
  nutrient,
  n = 10,
  groups = NULL,
  type = c("food", "all", "preparation"),
  basis = c("100g", "100kcal", "1000kcal")
)
```

## Arguments

- nutrient:

  Single nutrient variable name (e.g., \`"iron"\`, \`"protein"\`,
  \`"vitamin_c"\`).

- n:

  Number of top records to return (default \`10\`).

- groups:

  Optional character vector of food group codes (\`"A"\`–\`"U"\`,
  \`"S"\`).

- type:

  Record type filter: \`"food"\` (default, Groups A–U), \`"all"\`, or
  \`"preparation"\`.

- basis:

  Ranking basis: \`"100g"\` (default), \`"100kcal"\`, or \`"1000kcal"\`.

## Value

A ranked tibble of top nutrient sources.

## Examples

``` r
food_top("vitamin_c", n = 10, groups = "C")
#> # A tibble: 10 × 13
#>     rank record_id food_code food_name_clean  food_group_code food_group stratum
#>    <int> <chr>     <chr>     <chr>            <chr>           <chr>      <chr>  
#>  1     1 C9        C 9       Camu-camu        C               Frutas y … NA     
#>  2     2 C89       C 89      Tumbo serrano s… C               Frutas y … NA     
#>  3     3 C21       C 21      Granadilla, jug… C               Frutas y … NA     
#>  4     4 C44       C 44      Marañón          C               Frutas y … NA     
#>  5     5 C48       C 48      Naranja          C               Frutas y … NA     
#>  6     6 C110      C 110     Kiwi, sin cásca… C               Frutas y … NA     
#>  7     7 C126      C 126     Naranja, jugo n… C               Frutas y … NA     
#>  8     8 C130      C 130     Naranjilla       C               Frutas y … NA     
#>  9     9 C152      C 152     Mango Edward     C               Frutas y … NA     
#> 10    10 C23       C 23      Guayaba          C               Frutas y … NA     
#> # ℹ 6 more variables: basis <chr>, nutrient <chr>, unit <chr>, value <dbl>,
#> #   value_per_100g <dbl>, energy_kcal_per_100g <dbl>
food_top("calcium", n = 8, type = "food")
#> # A tibble: 8 × 13
#>    rank record_id food_code food_name_clean   food_group_code food_group stratum
#>   <int> <chr>     <chr>     <chr>             <chr>           <chr>      <chr>  
#> 1     1 B59       B 59      "Muña, seca"      B               Verduras,… NA     
#> 2     2 B121      B 121     "Tomillo seco"    B               Verduras,… NA     
#> 3     3 B113      B 113     "Llampun Cjana \… B               Verduras,… NA     
#> 4     4 B129      B 129     "Orégano, seco"   B               Verduras,… NA     
#> 5     5 G16       G 16      "Queso parmesano… G               Leches y … NA     
#> 6     6 G4        G 4       "Leche en polvo … G               Leches y … NA     
#> 7     7 L20       L 20      "Canela, molida"  L               Misceláne… NA     
#> 8     8 B109      B 109     "Estragón, secos" B               Verduras,… NA     
#> # ℹ 6 more variables: basis <chr>, nutrient <chr>, unit <chr>, value <dbl>,
#> #   value_per_100g <dbl>, energy_kcal_per_100g <dbl>
```
