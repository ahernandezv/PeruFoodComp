# Evaluate Analytical Completeness Coverage of TPCA 2023

Computes nutritional data coverage summarized by \`"nutrient"\`,
\`"group"\`, \`"record_type"\`, or \`"data_origin"\`.

## Usage

``` r
data_coverage(
  data = NULL,
  by = c("nutrient", "group", "record_type", "data_origin")
)
```

## Arguments

- data:

  Optional food composition tibble (defaults to \[tpca2023\]).

- by:

  Grouping dimension: \`"nutrient"\` (default), \`"group"\`,
  \`"record_type"\`, or \`"data_origin"\`.

## Value

A tibble of completeness metrics.

## Examples

``` r
data_coverage(by = "group")
#> # A tibble: 15 × 8
#>    food_group_code food_group               n_records n_unique_codes total_cells
#>    <chr>           <chr>                        <int>          <int>       <int>
#>  1 S               Alimentos preparados          1103            567       24266
#>  2 Q               Alimentos infantiles            18             18         396
#>  3 B               Verduras, hortalizas y …       133            133        2926
#>  4 G               Leches y derivados              38             38         836
#>  5 C               Frutas y derivados             170            170        3740
#>  6 L               Misceláneos                     51             51        1122
#>  7 T               Leguminosas y derivados         88             88        1936
#>  8 F               Carnes y derivados             134            134        2948
#>  9 K               Productos azucarados             8              8         176
#> 10 D               Grasas, aceites y oleag…        49             49        1078
#> 11 E               Pescados y mariscos            103            103        2266
#> 12 A               Cereales y derivados           198            198        4356
#> 13 U               Tubérculos, raíces y de…        87             87        1914
#> 14 H               Bebidas (alcohólicas y …        32             32         704
#> 15 J               Huevos y derivados              16             16         352
#> # ℹ 3 more variables: reported_cells <dbl>, mean_nutrients_per_record <dbl>,
#> #   pct_coverage <dbl>
data_coverage(by = "record_type")
#> # A tibble: 2 × 7
#>   record_type n_records n_unique_codes total_cells reported_cells
#>   <chr>           <int>          <int>       <int>          <dbl>
#> 1 preparation      1103            567       24266          22424
#> 2 food             1125           1125       24750          18197
#> # ℹ 2 more variables: mean_nutrients_per_record <dbl>, pct_coverage <dbl>
```
