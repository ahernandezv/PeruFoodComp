# Catalog of Prepared Foods and Dishes (Group S)

Catalog of the 567 unique prepared foods and dishes in Group S
(\*Alimentos preparados\*) of the 2023 Peruvian Food Composition Tables,
summarizing the 1,103 socioeconomic-stratum (ENCONUT INEI-CENAN) and
laboratory-analyzed records stored in \[tpca2023\].

## Usage

``` r
tpca_preparations
```

## Format

A tibble with 567 rows and 13 variables (\`food_code\`,
\`food_code_norm\`, \`subgroup_code\`, \`subgroup\`, \`food_name\`,
\`food_name_clean\`, \`n_records\`, \`n_strata\`, \`strata_available\`,
\`data_origin\`, \`source_note\`, \`mean_nutrients_reported\`,
\`pdf_page_start\`, \`pdf_page_end\`).

## Source

Reyes Garcia et al. (2023), INS/MINSA/CENAN (ISBN 978-612-310-178-7).

## Examples

``` r
head(tpca_preparations)
#> # A tibble: 6 × 14
#>   food_code food_code_norm subgroup_code subgroup food_name      food_name_clean
#>   <chr>     <chr>          <chr>         <chr>    <chr>          <chr>          
#> 1 SE 1      SE1            SE            Entradas Aguadito de p… Aguadito de po…
#> 2 SE 2      SE2            SE            Entradas Aguadito de p… Aguadito de pe…
#> 3 SE 3      SE3            SE            Entradas Alita broaste… Alita broaster…
#> 4 SE 4      SE4            SE            Entradas Ancoquis en s… Ancoquis en sa…
#> 5 SE 5      SE5            SE            Entradas Atún vegano    Atún vegano    
#> 6 SE 6      SE6            SE            Entradas Caldo          Caldo          
#> # ℹ 8 more variables: n_records <int>, n_strata <int>, strata_available <chr>,
#> #   data_origin <chr>, source_note <chr>, mean_nutrients_reported <dbl>,
#> #   pdf_page_start <int>, pdf_page_end <int>
```
