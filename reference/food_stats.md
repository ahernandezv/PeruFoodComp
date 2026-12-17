# Descriptive Statistics of Nutritional Composition by Food Group

Computes comprehensive parametric and non-parametric descriptive
statistics (\`n_total\`, \`n_valid\`, \`n_missing\`, \`pct_missing\`,
\`n_zero\`, \`mean\`, \`sd\`, \`cv_pct\`, \`min\`, \`p25\`, \`median\`,
\`p75\`, \`iqr\`, \`max\`, \`skewness\`) across Peruvian food groups or
the complete table.

## Usage

``` r
food_stats(
  nutrients = NULL,
  by_group = TRUE,
  type = c("food", "all", "preparation"),
  groups = NULL
)
```

## Arguments

- nutrients:

  Optional character vector of nutrients (all 22 by default).

- by_group:

  Logical; if \`TRUE\` (default), stratifies statistics by
  \`food_group_code\` and \`food_group\`.

- type:

  Record subset: \`"food"\` (default, Groups A–U), \`"all"\`, or
  \`"preparation"\`.

- groups:

  Optional character vector of food group codes.

## Value

A tibble of descriptive statistics with units.

## Examples

``` r
food_stats(nutrients = c("protein", "iron"), groups = c("A", "T", "F"))
#> # A tibble: 6 × 19
#>   food_group_code food_group            nutrient unit  n_total n_valid n_missing
#>   <chr>           <chr>                 <chr>    <chr>   <int>   <int>     <int>
#> 1 A               Cereales y derivados  protein  g         198     198         0
#> 2 A               Cereales y derivados  iron     mg        198     193         5
#> 3 F               Carnes y derivados    protein  g         134     134         0
#> 4 F               Carnes y derivados    iron     mg        134     128         6
#> 5 T               Leguminosas y deriva… protein  g          88      88         0
#> 6 T               Leguminosas y deriva… iron     mg         88      88         0
#> # ℹ 12 more variables: pct_missing <dbl>, n_zero <int>, mean <dbl>, sd <dbl>,
#> #   cv_pct <dbl>, min <dbl>, p25 <dbl>, median <dbl>, p75 <dbl>, iqr <dbl>,
#> #   max <dbl>, skewness <dbl>
food_stats(nutrients = "energy_kcal", by_group = FALSE)
#> # A tibble: 1 × 17
#>   nutrient unit  n_total n_valid n_missing pct_missing n_zero  mean    sd cv_pct
#>   <chr>    <chr>   <int>   <int>     <int>       <dbl>  <int> <dbl> <dbl>  <dbl>
#> 1 energy_… kcal     1125    1125         0           0      1  203.  171.   84.6
#> # ℹ 7 more variables: min <dbl>, p25 <dbl>, median <dbl>, p75 <dbl>, iqr <dbl>,
#> #   max <dbl>, skewness <dbl>
```
