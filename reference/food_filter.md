# Filter Peruvian Foods by Nutritional Characteristics

Filters \[tpca2023\] by user-specified tidy nutritional expressions
(e.g., \`iron \>= 5, protein \>= 15\`) and/or a named list of \`\[min,
max\]\` range constraints.

## Usage

``` r
food_filter(
  ...,
  constraints = NULL,
  type = c("all", "food", "preparation"),
  groups = NULL
)
```

## Arguments

- ...:

  Tidy logical filter expressions evaluated on \[tpca2023\] columns
  (e.g., \`protein \>= 12\`, \`iron \>= 4\`, \`sodium \<= 100\`).

- constraints:

  Optional named list mapping nutrient names to numeric vectors of
  length 2 \`c(min, max)\` (use \`-Inf\` or \`Inf\` for one-sided
  bounds).

- type:

  Record type: \`"all"\` (default), \`"food"\`, or \`"preparation"\`.

- groups:

  Optional character vector of food group codes.

## Value

A filtered tibble of records from \[tpca2023\].

## Examples

``` r
high_iron <- food_filter(iron >= 10, protein >= 15, type = "food")
high_iron[, c("food_code", "food_name_clean", "protein", "iron")]
#> # A tibble: 27 × 4
#>    food_code food_name_clean                        protein  iron
#>    <chr>     <chr>                                    <dbl> <dbl>
#>  1 A 8       "Cañihua, variedad amarilla"              15.7  10.8
#>  2 A 80      "Cañihua, harina de"                      15.2  15.2
#>  3 B 109     "Estragón, secos"                         22.8  32.3
#>  4 B 113     "Llampun Cjana \"Cjana-cjana\""           29.5  41.1
#>  5 D 39      "Ajonjolí, semilla de"                    17.7  14.6
#>  6 E 2       "Aska (crustáceo), al estado natural"     56.6  76.9
#>  7 E 3       "Aska, sometido a cocción (crustáceo)"    56    75  
#>  8 F 29      "Pollo, sangre de, sancochada sin sal"    19.8  52  
#>  9 F 30      "Pollo, sangre cruda de"                  15    27.3
#> 10 F 33      "Res, bazo de"                            18.9  28.7
#> # ℹ 17 more rows

low_na <- food_filter(constraints = list(potassium = c(500, Inf), sodium = c(0, 30)),
                      groups = c("A", "T", "U"))
head(low_na[, c("food_code", "food_name_clean", "potassium", "sodium")])
#> # A tibble: 6 × 4
#>   food_code food_name_clean              potassium sodium
#>   <chr>     <chr>                            <dbl>  <dbl>
#> 1 A 51      Quinua blanca, (Junín)             776     30
#> 2 A 52      Quinua blanca (Puno)               776     30
#> 3 A 54      Quinua                             776     30
#> 4 A 55      Quinua dulce, blanca (Junín)       776     30
#> 5 A 56      Quinua dulce, blanca (Puno)        776     30
#> 6 A 57      Quinua dulce, rosada (Junín)       776     30
```
