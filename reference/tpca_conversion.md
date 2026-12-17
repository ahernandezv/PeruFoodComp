# Nitrogen-to-Protein and Nutritional Conversion Factors (TPCA 2023 Table 5 & Page 7)

Conversion factors published in the 2023 Peruvian Food Composition
Tables, including food-specific Kjeldahl nitrogen-to-protein factors
from Table 5 (page 8; Jones, 1941), energy unit conversion (\`1 kcal =
4.184 kJ\`), general Atwater reference factors, and provitamin A
carotenoid equivalence factors (page 7).

## Usage

``` r
tpca_conversion
```

## Format

A tibble with 21 rows and 9 variables.

## Source

Reyes Garcia et al. (2023), INS/MINSA/CENAN, pp. 7–8; Jones (1941).

## Examples

``` r
tpca_conversion[, c("factor_type", "item_en", "factor_value", "from_unit", "to_unit")]
#> # A tibble: 21 × 5
#>    factor_type         item_en                    factor_value from_unit to_unit
#>    <chr>               <chr>                             <dbl> <chr>     <chr>  
#>  1 nitrogen_to_protein Refined wheat flour and d…         5.7  g N       g prot…
#>  2 nitrogen_to_protein Whole wheat                        5.83 g N       g prot…
#>  3 nitrogen_to_protein Oats, barley, rye                  5.83 g N       g prot…
#>  4 nitrogen_to_protein Polished rice                      5.95 g N       g prot…
#>  5 nitrogen_to_protein Almonds and almond bevera…         5.18 g N       g prot…
#>  6 nitrogen_to_protein Brazil nuts                        5.46 g N       g prot…
#>  7 nitrogen_to_protein Peanuts (with and without…         5.46 g N       g prot…
#>  8 nitrogen_to_protein Soybean and soy derivativ…         5.71 g N       g prot…
#>  9 nitrogen_to_protein Coconut, chestnuts, cashe…         5.3  g N       g prot…
#> 10 nitrogen_to_protein Milk and dairy products            6.38 g N       g prot…
#> # ℹ 11 more rows
```
