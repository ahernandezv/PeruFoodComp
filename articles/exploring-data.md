# 2. Exploring Peruvian Food Composition Data

## Structure of the 2023 Peruvian Food Composition Tables

``` r

library(PeruFoodComp)
```

The TPCA 2023 database comprises **14 individual food groups** (`A`
through `U`, totaling 1,125 foods expressed per 100 g of edible portion)
and **Group S** (*Alimentos preparados*, comprising 567 unique dish
codes across 1,103 records stratified by socioeconomic strata `A`–`E`
from the INEI-CENAN ENCONUT survey and 53 laboratory-analyzed
preparations):

``` r

food_groups()[, c("food_group_code", "food_group", "food_group_en", "n_unique_codes", "n_records")]
#> # A tibble: 15 × 5
#>    food_group_code food_group             food_group_en n_unique_codes n_records
#>    <chr>           <chr>                  <chr>                  <int>     <int>
#>  1 A               Cereales y derivados   Cereals and …            198       198
#>  2 B               Verduras, hortalizas … Vegetables a…            133       133
#>  3 C               Frutas y derivados     Fruits and d…            170       170
#>  4 D               Grasas, aceites y ole… Fats, oils, …             49        49
#>  5 E               Pescados y mariscos    Fish and she…            103       103
#>  6 F               Carnes y derivados     Meats and de…            134       134
#>  7 G               Leches y derivados     Milk and dai…             38        38
#>  8 H               Bebidas (alcohólicas … Beverages (a…             32        32
#>  9 J               Huevos y derivados     Eggs and der…             16        16
#> 10 K               Productos azucarados   Sugary produ…              8         8
#> 11 L               Misceláneos            Miscellaneou…             51        51
#> 12 Q               Alimentos infantiles   Infant foods              18        18
#> 13 T               Leguminosas y derivad… Legumes and …             88        88
#> 14 U               Tubérculos, raíces y … Tubers, root…             87        87
#> 15 S               Alimentos preparados   Prepared foo…            567      1103
```

## Inspecting Nutritional Components and FAO/INFOODS Identifiers

All 22 published components are mapped to FAO/INFOODS tagnames, units,
and official decimal precision (Tables 3 and 6 of TPCA 2023):

``` r

nutrient_info()[, c("variable_name", "spanish_name", "unit_display", "decimal_places", "infoods_tagname", "pct_reported_total")]
#> # A tibble: 22 × 6
#>    variable_name        spanish_name unit_display decimal_places infoods_tagname
#>    <chr>                <chr>        <chr>                 <int> <chr>          
#>  1 energy_kcal          Energía (kc… kcal                      0 ENERC_KCAL     
#>  2 energy_kj            Energía (kJ) kJ                        0 ENERC_KJ       
#>  3 water                Agua         g                         1 WATER          
#>  4 protein              Proteínas    g                         1 PROCNT         
#>  5 fat                  Grasa total  g                         1 FAT            
#>  6 carbohydrate_total   Carbohidrat… g                         1 CHOCDF         
#>  7 carbohydrate_availa… Carbohidrat… g                         1 CHOAVL         
#>  8 fiber                Fibra dieta… g                         1 FIBTG          
#>  9 ash                  Cenizas      g                         1 ASH            
#> 10 calcium              Calcio       mg                        0 CA             
#> # ℹ 12 more rows
#> # ℹ 1 more variable: pct_reported_total <dbl>
```

## Searching with Diacritic Tolerance and Approximate Matching

[`food_search()`](../reference/food_search.md) normalizes Spanish
accents/tildes (`á`, `é`, `í`, `ó`, `ú`, `ñ`, `ü`) and never silently
selects ambiguous items:

``` r

# Searching without tildes ("aji charapita", "platano") finds exact official Spanish records
food_search("aji charapita")[, c("food_code", "food_name_clean", "match_type", "vitamin_c", "carotene_equivalents")]
#> # A tibble: 1 × 5
#>   food_code food_name_clean            match_type vitamin_c carotene_equivalents
#>   <chr>     <chr>                      <chr>          <dbl>                <dbl>
#> 1 B 90      Ají charapita, con pepas … prefix          4.26                   NA

# Approximate (fuzzy) search surfaces candidates transparently with match scores
food_search("kinua", groups = "A", fuzzy = TRUE, max_distance = 0.25, limit = 6)[, c("food_code", "food_name_clean", "match_type", "match_score")]
#> # A tibble: 6 × 4
#>   food_code food_name_clean    match_type match_score
#>   <chr>     <chr>              <chr>            <dbl>
#> 1 A 54      Quinua             fuzzy             0.96
#> 2 A 53      Quinua cocida      fuzzy             0.96
#> 3 A 58      Quinua, harina de  fuzzy             0.96
#> 4 A 61      Quinua, sémola de  fuzzy             0.96
#> 5 A 50      Quinua, afrecho de fuzzy             0.96
#> 6 A 59      Quinua, hojuela de fuzzy             0.96
```

## Multi-Criteria Nutritional Filtering

Use [`food_filter()`](../reference/food_filter.md) with tidy expressions
or programmatic range constraints:

``` r

# Peruvian foods with >= 8 mg iron and >= 12 g protein per 100 g
rich_fe <- food_filter(iron >= 8, protein >= 12, type = "food")
head(rich_fe[, c("food_code", "food_name_clean", "food_group_code", "protein", "iron", "zinc")], 10)
#> # A tibble: 10 × 6
#>    food_code food_name_clean                 food_group_code protein  iron  zinc
#>    <chr>     <chr>                           <chr>             <dbl> <dbl> <dbl>
#>  1 A 8       "Cañihua, variedad amarilla"    A                  15.7 10.8  NA   
#>  2 A 9       "Cañihua gris"                  A                  14   13    NA   
#>  3 A 10      "Cañihua, hojuela de"           A                  14.5 17.1   4.55
#>  4 A 11      "Cañihua parda"                 A                  13.8 15    NA   
#>  5 A 58      "Quinua, harina de"             A                  12.4  9.65  5.19
#>  6 A 80      "Cañihua, harina de"            A                  15.2 15.2   5.68
#>  7 A 184     "Palitos de harina de trigo co… A                  14.2  8.44  1.26
#>  8 B 92      "Ají colorado seco, sin pepas"  B                  12.5 11.1   1.12
#>  9 B 109     "Estragón, secos"               B                  22.8 32.3   3.9 
#> 10 B 113     "Llampun Cjana \"Cjana-cjana\"" B                  29.5 41.1  NA
```

## Consulting Prepared Foods and Socioeconomic Strata (Group S)

``` r

# Catalog view of Entradas (SE)
head(food_preparations(subgroup = "SE", detail = "catalog")[, c("food_code", "food_name_clean", "n_strata", "strata_available")], 6)
#> # A tibble: 6 × 4
#>   food_code food_name_clean                        n_strata strata_available
#>   <chr>     <chr>                                     <int> <chr>           
#> 1 SE 1      Aguadito de pollo                             5 A, B, C, D, E   
#> 2 SE 2      Aguadito de pescado                           2 C, E            
#> 3 SE 3      Alita broaster con ensalada de lechuga        1 D               
#> 4 SE 4      Ancoquis en salsa roja                        1 B               
#> 5 SE 5      Atún vegano                                   1 C               
#> 6 SE 6      Caldo                                         1 E

# Comparing Aguadito de pollo (SE 1) across socioeconomic strata A-E
food_get("SE 1")[, c("record_id", "food_name_clean", "stratum", "energy_kcal", "protein", "sodium")]
#> Note: Code 'SE 1' (Aguadito de pollo) spans 5 socioeconomic strata (A, B, C, D, E); returning all strata.
#> # A tibble: 5 × 6
#>   record_id food_name_clean   stratum energy_kcal protein sodium
#>   <chr>     <chr>             <chr>         <dbl>   <dbl>  <dbl>
#> 1 SE1_A     Aguadito de pollo A                38     2       80
#> 2 SE1_B     Aguadito de pollo B                43     2.9    233
#> 3 SE1_C     Aguadito de pollo C                45     2.4    212
#> 4 SE1_D     Aguadito de pollo D                41     2.3    134
#> 5 SE1_E     Aguadito de pollo E                45     2.3    196
```

*Data Source: Tablas Peruanas de Composición de Alimentos 2023
(INS/MINSA/CENAN).*
