# 3. Nutrient Composition Analysis

## Multi-Basis Nutrient Calculations

`PeruFoodComp` supports five analytical bases: `100g`, consumed edible
`grams`, user-defined `portion`, `100kcal`, and `1000kcal`. Missing
values (`NA`, printed as `•` in the official PDF) are strictly preserved
and never converted to zero.

``` r

library(PeruFoodComp)

# 1. Consumed edible grams (e.g., 45 g of kiwicha, A 1)
food_calculate("A 1", grams = 45, basis = "grams",
               nutrients = c("energy_kcal", "protein", "fiber", "calcium", "iron", "sodium"))
#> # A tibble: 1 × 15
#>   record_id food_code food_name_clean   food_group_code food_group stratum basis
#>   <chr>     <chr>     <chr>             <chr>           <chr>      <chr>   <chr>
#> 1 A1        A 1       Kiwicha, achita … A               Cereales … NA      45 g 
#> # ℹ 8 more variables: reference_amount <dbl>, scaling_factor <dbl>,
#> #   energy_kcal <dbl>, protein <dbl>, fiber <dbl>, calcium <dbl>, iron <dbl>,
#> #   sodium <dbl>

# 2. Custom portion size (e.g., 180 g serving of yellow sweet potato, U 3)
food_calculate("U 3", basis = "portion", portion_g = 180,
               nutrients = c("energy_kcal", "carbohydrate_total", "fiber", "vitamin_a", "vitamin_c"))
#> # A tibble: 1 × 14
#>   record_id food_code food_name_clean   food_group_code food_group stratum basis
#>   <chr>     <chr>     <chr>             <chr>           <chr>      <chr>   <chr>
#> 1 U3        U 3       Camote amarillo … U               Tubérculo… NA      port…
#> # ℹ 7 more variables: reference_amount <dbl>, scaling_factor <dbl>,
#> #   energy_kcal <dbl>, carbohydrate_total <dbl>, fiber <dbl>, vitamin_a <dbl>,
#> #   vitamin_c <dbl>
```

## Differentiating Reported Table Energy vs. Conversion-Factor Estimates

TPCA 2023 calculates energy using food-specific FAO/Atwater factors
(`tpca_atwater`, Table 4, p. 8), applying available carbohydrates when
dietary fiber is determined and total carbohydrates otherwise (PDF
p. 7). [`food_energy()`](../reference/food_energy.md) contrasts the
official published energy against general and food-specific Atwater
estimates:

``` r

food_energy(c("A 1", "A 3", "F 83", "T 2"), grams = 100)
#> # A tibble: 4 × 11
#>   record_id food_code food_name_clean            grams reported_kcal reported_kj
#>   <chr>     <chr>     <chr>                      <dbl>         <dbl>       <dbl>
#> 1 A1        A 1       Kiwicha, achita o achis o…   100           351        1469
#> 2 A3        A 3       Arroz blanco corriente       100           358        1500
#> 3 F83       F 83      Pollo, pechuga de, sin pi…   100           201         841
#> 4 T2        T 2       Arveja, fresca sin vaina     100            85         357
#> # ℹ 5 more variables: expected_kj_from_kcal <dbl>, atwater_general_kcal <dbl>,
#> #   atwater_general_kj <dbl>, carbohydrate_basis_used <chr>,
#> #   diff_reported_vs_atwater_kcal <dbl>

# Applying exact Table 4 specific Atwater factors for white polished rice (A 3)
tpca_atwater[tpca_atwater$food_item_es == "Arroz, blanco o pulido",
             c("food_item_es", "protein_kcal_g", "fat_kcal_g", "carbohydrate_kcal_g")]
#> # A tibble: 1 × 4
#>   food_item_es           protein_kcal_g fat_kcal_g carbohydrate_kcal_g
#>   <chr>                           <dbl>      <dbl>               <dbl>
#> 1 Arroz, blanco o pulido           3.82       8.37                4.16

food_energy("A 3", specific_factors = c(protein = 3.82, fat = 8.37, carbohydrate = 4.16))
#> # A tibble: 1 × 13
#>   record_id food_code food_name_clean        grams reported_kcal reported_kj
#>   <chr>     <chr>     <chr>                  <dbl>         <dbl>       <dbl>
#> 1 A3        A 3       Arroz blanco corriente   100           358        1500
#> # ℹ 7 more variables: expected_kj_from_kcal <dbl>, atwater_general_kcal <dbl>,
#> #   atwater_general_kj <dbl>, carbohydrate_basis_used <chr>,
#> #   diff_reported_vs_atwater_kcal <dbl>, atwater_specific_kcal <dbl>,
#> #   atwater_specific_kj <dbl>
```

## Macronutrient Energy Distribution and Isoenergetic Density

``` r

food_energy_distribution(c("A 1", "E 32", "G 14", "T 2", "U 3"))
#> # A tibble: 5 × 14
#>   record_id food_code food_name_clean   reported_energy_kcal atwater_energy_kcal
#>   <chr>     <chr>     <chr>                            <dbl>               <dbl>
#> 1 A1        A 1       Kiwicha, achita …                  351               368. 
#> 2 E32       E 32      Pescado bonito, …                  184               175. 
#> 3 G14       G 14      Queso fresco de …                  265               265  
#> 4 T2        T 2       Arveja, fresca s…                   85                98.8
#> 5 U3        U 3       Camote amarillo …                   95                95.8
#> # ℹ 9 more variables: protein_kcal <dbl>, fat_kcal <dbl>,
#> #   carbohydrate_kcal <dbl>, fiber_kcal <dbl>, pct_protein <dbl>,
#> #   pct_fat <dbl>, pct_carbohydrate <dbl>, pct_fiber <dbl>,
#> #   carbohydrate_basis <chr>

food_density(c("B 1", "F 29", "A 56"), per_kcal = 100,
             nutrients = c("protein", "iron", "calcium", "vitamin_c"))
#> # A tibble: 3 × 10
#>   record_id food_code food_name_clean       food_group_code reported_energy_kcal
#>   <chr>     <chr>     <chr>                 <chr>                          <dbl>
#> 1 B1        B 1       Acelga, hojas de, si… B                                  8
#> 2 F29       F 29      Pollo, sangre de, sa… F                                 89
#> 3 A56       A 56      Quinua dulce, blanca… A                                349
#> # ℹ 5 more variables: per_kcal <dbl>, protein <dbl>, iron <dbl>, calcium <dbl>,
#> #   vitamin_c <dbl>
```

## Ranking, Ratios, and Multivariate Nutritional Similarity

``` r

# Top 6 vitamin C sources among Peruvian fruits (Group C)
food_top("vitamin_c", n = 6, groups = "C")[, c("rank", "food_code", "food_name_clean", "value", "unit")]
#> # A tibble: 6 × 5
#>    rank food_code food_name_clean                        value unit 
#>   <int> <chr>     <chr>                                  <dbl> <chr>
#> 1     1 C 9       Camu-camu                             2780   mg   
#> 2     2 C 89      Tumbo serrano sin cáscara o poro poro  160.  mg   
#> 3     3 C 21      Granadilla, jugo enlatado de           130.  mg   
#> 4     4 C 44      Marañón                                108   mg   
#> 5     5 C 48      Naranja                                 92.3 mg   
#> 6     6 C 110     Kiwi, sin cáscara                       86.8 mg

# Potassium-to-sodium ratio in tubers (Group U)
food_ratio("potassium", "sodium", groups = "U", top_n = 5)
#> # A tibble: 5 × 9
#>   record_id food_code food_name_clean  food_group_code numerator numerator_value
#>   <chr>     <chr>     <chr>            <chr>           <chr>               <dbl>
#> 1 U82       U 82      "Papa \"cóctel\… U               potassium             457
#> 2 U47       U 47      "Maca, harina d… U               potassium             609
#> 3 U85       U 85      "Papa morada si… U               potassium             306
#> 4 U53       U 53      "Papa canchan"   U               potassium             477
#> 5 U1        U 1       "Arracacha o ra… U               potassium             453
#> # ℹ 3 more variables: denominator <chr>, denominator_value <dbl>, ratio <dbl>

# Standardized Euclidean similarity to Quinua blanca de Puno (A 56)
# Note: Mathematical profile proximity does NOT imply clinical or dietetic equivalence.
food_similar("A 56", n = 5)[, c("rank", "food_code", "food_name_clean", "distance", "similarity_index", "protein", "iron")]
#> # A tibble: 5 × 7
#>    rank food_code food_name_clean        distance similarity_index protein  iron
#>   <int> <chr>     <chr>                     <dbl>            <dbl>   <dbl> <dbl>
#> 1     1 A 60      Quinua rosada (Puno)      0.148            0.872    12.5  5.2 
#> 2     2 A 55      Quinua dulce, blanca …    0.239            0.807    11.1  4.3 
#> 3     3 A 57      Quinua dulce, rosada …    0.267            0.789    12.3  4.3 
#> 4     4 A 54      Quinua                    0.479            0.676    13.6  7.5 
#> 5     5 A 52      Quinua blanca (Puno)      0.612            0.620    13.3  4.31
```

*Data Source: Tablas Peruanas de Composición de Alimentos 2023
(INS/MINSA/CENAN).*
