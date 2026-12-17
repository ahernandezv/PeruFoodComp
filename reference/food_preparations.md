# Consult Prepared Foods and Dishes (Group S)

Queries Group S (\*Alimentos preparados\*) from the 2023 Peruvian Food
Composition Tables, returning either the 567-item preparation catalog
(\[tpca_preparations\]) or the 1,103 stratified nutritional records from
\[tpca2023\].

## Usage

``` r
food_preparations(
  subgroup = NULL,
  stratum = NULL,
  detail = c("catalog", "records")
)
```

## Arguments

- subgroup:

  Optional character vector filtering Group S subgroups by code
  (\`"SE"\`, \`"SS"\`, \`"SR"\`, \`"SB"\`, \`"SP"\`) or Spanish name
  (\`"Entradas"\`, \`"Segundos"\`, \`"Refrescos"\`, \`"Bebidas para
  desayuno"\`, \`"Postres"\`).

- stratum:

  Optional socioeconomic stratum filter (\`"A"\`–\`"E"\`). When supplied
  with \`detail = "catalog"\`, keeps preparations that include at least
  one of the requested strata.

- detail:

  Either \`"catalog"\` (default, 567 unique preparation codes) or
  \`"records"\` (1,103 full nutritional rows across strata).

## Value

A tibble of prepared foods.

## Examples

``` r
head(food_preparations(subgroup = "SE"))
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
head(food_preparations(subgroup = "SP", stratum = "A", detail = "records")[, 1:13])
#> # A tibble: 6 × 13
#>   record_id food_code food_code_norm food_name   food_name_clean food_group_code
#>   <chr>     <chr>     <chr>          <chr>       <chr>           <chr>          
#> 1 SP1_A     SP 1      SP1            Arroz con … Arroz con leche S              
#> 2 SP3_A     SP 3      SP3            Budín de p… Budín de pan    S              
#> 3 SP4_A     SP 4      SP4            Compota de… Compota de fru… S              
#> 4 SP9_A     SP 9      SP9            Flan        Flan            S              
#> 5 SP10_A    SP 10     SP10           Gelatina    Gelatina        S              
#> 6 SP11_A    SP 11     SP11           Leche asada Leche asada     S              
#> # ℹ 7 more variables: food_group <chr>, record_type <chr>, subgroup_code <chr>,
#> #   subgroup <chr>, stratum <chr>, energy_kcal <dbl>, energy_kj <dbl>
```
