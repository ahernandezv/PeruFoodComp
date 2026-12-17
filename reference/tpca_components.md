# Dictionary of Nutritional Components and FAO/INFOODS Identifiers

Bilingual metadata dictionary for all 22 nutritional components reported
in the 2023 Peruvian Food Composition Tables, including original Spanish
names, standardized English \`snake_case\` names, units, Table 6 decimal
precision, FAO/INFOODS tagnames, analytical methods, special value
interpretations, and empirical completeness across foods and
preparations.

## Usage

``` r
tpca_components
```

## Format

A tibble with 22 rows and 23 variables.

## Source

Reyes Garcia et al. (2023), INS/MINSA/CENAN, Tables 3 and 6, pp. 7, 10.

## Examples

``` r
tpca_components[, c("variable_name", "spanish_name", "unit", "infoods_tagname")]
#> # A tibble: 22 × 4
#>    variable_name          spanish_name              unit  infoods_tagname
#>    <chr>                  <chr>                     <chr> <chr>          
#>  1 energy_kcal            Energía (kcal)            kcal  ENERC_KCAL     
#>  2 energy_kj              Energía (kJ)              kJ    ENERC_KJ       
#>  3 water                  Agua                      g     WATER          
#>  4 protein                Proteínas                 g     PROCNT         
#>  5 fat                    Grasa total               g     FAT            
#>  6 carbohydrate_total     Carbohidratos totales     g     CHOCDF         
#>  7 carbohydrate_available Carbohidratos disponibles g     CHOAVL         
#>  8 fiber                  Fibra dietaria            g     FIBTG          
#>  9 ash                    Cenizas                   g     ASH            
#> 10 calcium                Calcio                    mg    CA             
#> # ℹ 12 more rows
```
