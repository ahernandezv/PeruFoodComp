# Food and Preparation Groups in TPCA 2023

Official classification, bilingual descriptions, validated counts, and
PDF page ranges for the 14 food groups (A–U) and Group S (\*Alimentos
preparados\*) from Table 1 (page 5) of the 2023 Peruvian Food
Composition Tables.

## Usage

``` r
tpca_groups
```

## Format

A tibble with 15 rows and 12 variables.

## Source

Reyes Garcia et al. (2023), INS/MINSA/CENAN, Table 1, p. 5.

## Examples

``` r
tpca_groups[, c("food_group_code", "food_group", "n_unique_codes", "n_records")]
#> # A tibble: 15 × 4
#>    food_group_code food_group                           n_unique_codes n_records
#>    <chr>           <chr>                                         <int>     <int>
#>  1 A               Cereales y derivados                            198       198
#>  2 B               Verduras, hortalizas y derivados                133       133
#>  3 C               Frutas y derivados                              170       170
#>  4 D               Grasas, aceites y oleaginosas                    49        49
#>  5 E               Pescados y mariscos                             103       103
#>  6 F               Carnes y derivados                              134       134
#>  7 G               Leches y derivados                               38        38
#>  8 H               Bebidas (alcohólicas y analcohólica…             32        32
#>  9 J               Huevos y derivados                               16        16
#> 10 K               Productos azucarados                              8         8
#> 11 L               Misceláneos                                      51        51
#> 12 Q               Alimentos infantiles                             18        18
#> 13 T               Leguminosas y derivados                          88        88
#> 14 U               Tubérculos, raíces y derivados                   87        87
#> 15 S               Alimentos preparados                            567      1103
```
