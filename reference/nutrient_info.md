# Obtain Nutritional Component Metadata and FAO/INFOODS Definitions

Returns technical definitions, units, decimal precision, FAO/INFOODS
tagnames, analytical methods, special value conventions, and
completeness rates for the 22 nutritional components in \[tpca2023\].

## Usage

``` r
nutrient_info(nutrient = NULL, category = NULL)
```

## Arguments

- nutrient:

  Optional character vector of standardized English variable names
  (e.g., \`"iron"\`, \`"folate"\`), FAO/INFOODS tagnames (e.g.,
  \`"FE"\`, \`"CHOCDF"\`), or Spanish names.

- category:

  Optional category filter: \`"Energy"\`, \`"Macronutrients"\`,
  \`"Minerals"\`, or \`"Vitamins"\`.

## Value

A tibble subset of \[tpca_components\].

## Examples

``` r
nutrient_info(c("energy_kcal", "iron", "vitamin_a"))[, 1:9]
#> # A tibble: 3 × 9
#>   variable_name spanish_name english_name nutrient_group nutrient_group_es unit 
#>   <chr>         <chr>        <chr>        <chr>          <chr>             <chr>
#> 1 energy_kcal   Energía (kc… Energy (kil… Energy         Energía           kcal 
#> 2 iron          Hierro       Iron         Minerals       Minerales         mg   
#> 3 vitamin_a     Vitamina A … Total vitam… Vitamins       Vitaminas         ug   
#> # ℹ 3 more variables: unit_display <chr>, decimal_places <int>,
#> #   infoods_tagname <chr>
nutrient_info(category = "Minerals")[, c("variable_name", "spanish_name", "unit", "infoods_tagname")]
#> # A tibble: 6 × 4
#>   variable_name spanish_name unit  infoods_tagname
#>   <chr>         <chr>        <chr> <chr>          
#> 1 calcium       Calcio       mg    CA             
#> 2 phosphorus    Fósforo      mg    P              
#> 3 zinc          Zinc         mg    ZN             
#> 4 iron          Hierro       mg    FE             
#> 5 sodium        Sodio        mg    NA             
#> 6 potassium     Potasio      mg    K              
```
