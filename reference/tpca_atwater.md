# Specific Atwater Energy Conversion Factors (TPCA 2023 Table 4)

Food-specific Atwater energy conversion factors (in kcal/g and kJ/g for
protein, fat, and total carbohydrate) transcribed verbatim from Table 4
(page 8) of the 2023 Peruvian Food Composition Tables (originally
adapted from FAO Food and Nutrition Paper No. 77, 2005).

## Usage

``` r
tpca_atwater
```

## Format

A tibble with 27 rows and 11 variables.

## Source

Reyes Garcia et al. (2023), INS/MINSA/CENAN, Table 4, p. 8; FAO (2005).

## Examples

``` r
head(tpca_atwater)
#> # A tibble: 6 × 11
#>   category_es  category_en food_item_es food_item_en protein_kcal_g protein_kj_g
#>   <chr>        <chr>       <chr>        <chr>                 <dbl>        <dbl>
#> 1 Huevos, pro… Eggs, meat… Huevos       Eggs                   4.36         18.2
#> 2 Huevos, pro… Eggs, meat… Carne / pes… Meat / fish            4.27         17.9
#> 3 Huevos, pro… Eggs, meat… Leche / pro… Milk / dair…           4.27         17.9
#> 4 Grasas y ac… Fats and o… Mantequilla  Butter                 4.27         17.9
#> 5 Grasas y ac… Fats and o… Margarina, … Vegetable m…           4.27         17.9
#> 6 Grasas y ac… Fats and o… Otras grasa… Other veget…          NA            NA  
#> # ℹ 5 more variables: fat_kcal_g <dbl>, fat_kj_g <dbl>,
#> #   carbohydrate_kcal_g <dbl>, carbohydrate_kj_g <dbl>, notes <chr>
```
