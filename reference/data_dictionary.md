# Retrieve the Bilingual Data Dictionary of PeruFoodComp

Returns the complete 36-variable bilingual data dictionary for
\[tpca2023\] (or the 22-row FAO/INFOODS nutritional component dictionary
when \`components_only = TRUE\`), linking original Spanish names,
standardized English \`snake_case\` names, units, FAO/INFOODS
identifiers, data types, sources, and special value rules.

## Usage

``` r
data_dictionary(language = c("both", "en", "es"), components_only = FALSE)
```

## Arguments

- language:

  Output columns language focus: \`"both"\` (default), \`"en"\`, or
  \`"es"\`.

- components_only:

  Logical; if \`TRUE\`, returns \[tpca_components\] directly. Default
  \`FALSE\`.

## Value

A tibble documenting all variables.

## Examples

``` r
head(data_dictionary())
#> # A tibble: 6 × 9
#>   variable_name   spanish_name      english_name unit  infoods_tagname data_type
#>   <chr>           <chr>             <chr>        <chr> <chr>           <chr>    
#> 1 record_id       Identificador ún… Unique reco… -     NA              character
#> 2 food_code       Código oficial T… Official TP… -     NA              character
#> 3 food_code_norm  Código TPCA norm… Compact nor… -     NA              character
#> 4 food_name       Nombre oficial d… Official Sp… -     NA              character
#> 5 food_name_clean Nombre limpio en… Clean Spani… -     NA              character
#> 6 food_group_code Código de grupo … Food group … -     NA              character
#> # ℹ 3 more variables: description_en <chr>, description_es <chr>, source <chr>
data_dictionary(components_only = TRUE)[, 1:8]
#> # A tibble: 22 × 8
#>    variable_name      spanish_name english_name nutrient_group nutrient_group_es
#>    <chr>              <chr>        <chr>        <chr>          <chr>            
#>  1 energy_kcal        Energía (kc… Energy (kil… Energy         Energía          
#>  2 energy_kj          Energía (kJ) Energy (kil… Energy         Energía          
#>  3 water              Agua         Water (mois… Macronutrients Macronutrientes …
#>  4 protein            Proteínas    Protein      Macronutrients Macronutrientes …
#>  5 fat                Grasa total  Total fat (… Macronutrients Macronutrientes …
#>  6 carbohydrate_total Carbohidrat… Total carbo… Macronutrients Macronutrientes …
#>  7 carbohydrate_avai… Carbohidrat… Available c… Macronutrients Macronutrientes …
#>  8 fiber              Fibra dieta… Total dieta… Macronutrients Macronutrientes …
#>  9 ash                Cenizas      Ash          Macronutrients Macronutrientes …
#> 10 calcium            Calcio       Calcium      Minerals       Minerales        
#> # ℹ 12 more rows
#> # ℹ 3 more variables: unit <chr>, unit_display <chr>, decimal_places <int>
```
