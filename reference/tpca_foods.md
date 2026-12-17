# Catalog of Individual Peruvian Foods (Groups A to U)

Catalog of the 1,125 individual foods across the 14 food groups (Groups
A–U) of the 2023 Peruvian Food Composition Tables, linked directly to
\[tpca2023\] without duplicating the 22 nutrient columns.

## Usage

``` r
tpca_foods
```

## Format

A tibble with 1,125 rows and 13 variables (\`record_id\`, \`food_code\`,
\`food_code_norm\`, \`food_name\`, \`food_name_clean\`,
\`food_group_code\`, \`food_group\`, \`is_imputed\`, \`data_origin\`,
\`source_note\`, \`n_nutrients_reported\`, \`pct_completeness\`,
\`pdf_page\`).

## Source

Reyes Garcia et al. (2023), INS/MINSA/CENAN (ISBN 978-612-310-178-7).

## Examples

``` r
head(tpca_foods)
#> # A tibble: 6 × 13
#>   record_id food_code food_code_norm food_name   food_name_clean food_group_code
#>   <chr>     <chr>     <chr>          <chr>       <chr>           <chr>          
#> 1 A1        A 1       A1             Kiwicha, a… Kiwicha, achit… A              
#> 2 A2        A 2       A2             Arroz pila… Arroz pilado o… A              
#> 3 A3        A 3       A3             Arroz blan… Arroz blanco c… A              
#> 4 A4        A 4       A4             Arroz con … Arroz con cásc… A              
#> 5 A5        A 5       A5             Avena enva… Avena envasada  A              
#> 6 A6        A 6       A6             Avena, hoj… Avena, hojuela… A              
#> # ℹ 7 more variables: food_group <chr>, is_imputed <lgl>, data_origin <chr>,
#> #   source_note <chr>, n_nutrients_reported <dbl>, pct_completeness <dbl>,
#> #   pdf_page <int>
```
