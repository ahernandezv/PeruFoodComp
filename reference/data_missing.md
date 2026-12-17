# Summarize Missing (\`NA\`) and Zero/Trace (\`0\`) Values Across Nutrients

Quantifies unreported values (\`NA\`, printed as bullet in TPCA 2023)
alongside zero/trace determinations (\`0\`, \`0.0\`, \`0.00\`) per
nutritional component and optionally per food group.

## Usage

``` r
data_missing(
  data = NULL,
  by_group = FALSE,
  type = c("all", "food", "preparation")
)
```

## Arguments

- data:

  Optional food composition tibble (defaults to \[tpca2023\]).

- by_group:

  Logical; stratify by \`food_group_code\` if \`TRUE\` (default
  \`FALSE\`).

- type:

  Record subset when \`data = NULL\`: \`"all"\` (default), \`"food"\`,
  or \`"preparation"\`.

## Value

A tibble with \`n_total\`, \`n_reported\`, \`n_missing\`,
\`pct_missing\`, \`pct_completeness\`, \`n_zero_or_trace\`, and
\`pct_zero_or_trace\`.

## Examples

``` r
head(data_missing(type = "food"))
#> # A tibble: 6 × 8
#>   nutrient           n_total n_reported n_missing pct_missing pct_completeness
#>   <chr>                <int>      <int>     <int>       <dbl>            <dbl>
#> 1 energy_kcal           1125       1125         0        0               100  
#> 2 energy_kj             1125       1125         0        0               100  
#> 3 water                 1125       1123         2        0.18             99.8
#> 4 protein               1125       1118         7        0.62             99.4
#> 5 fat                   1125       1118         7        0.62             99.4
#> 6 carbohydrate_total    1125       1086        39        3.47             96.5
#> # ℹ 2 more variables: n_zero_or_trace <int>, pct_zero_or_trace <dbl>
```
