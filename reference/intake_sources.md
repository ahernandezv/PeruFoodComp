# Identify Top Dietary Food Sources of a Target Nutrient

Computes the percentage contribution of individual foods (\`level =
"food"\`) or food groups (\`level = "group"\`) to total observed intake
of a specified nutrient in a dietary survey or cohort (classic
nutritional epidemiology "food sources of nutrients" analysis).

## Usage

``` r
intake_sources(
  intake,
  nutrient = "iron",
  top_n = 15,
  level = c("food", "group")
)
```

## Arguments

- intake:

  A \`"tpca_intake"\` object from \[intake_calculate()\].

- nutrient:

  Single nutrient name (default \`"iron"\`).

- top_n:

  Number of top contributing items to return (default \`15\`).

- level:

  Grouping resolution: \`"food"\` (default) or \`"group"\`.

## Value

A ranked tibble with \`nutrient\`, \`total_amount\`,
\`pct_contribution\`, and \`cumulative_pct\`.

## Examples

``` r
recall_df <- data.frame(
  participant_id = c("ID01", "ID01", "ID02", "ID02"),
  day = c(1, 1, 1, 1),
  food_code = c("A 1", "F 29", "A 56", "T 2"),
  grams = c(60, 80, 70, 120)
)
intake_sources(intake_calculate(recall_df), nutrient = "iron")
#> # A tibble: 4 × 13
#>   record_id food_name_clean               food_group_code food_group n_occasions
#>   <chr>     <chr>                         <chr>           <chr>            <int>
#> 1 F29       Pollo, sangre de, sancochada… F               Carnes y …           1
#> 2 A1        Kiwicha, achita o achis o am… A               Cereales …           1
#> 3 A56       Quinua dulce, blanca (Puno)   A               Cereales …           1
#> 4 T2        Arveja, fresca sin vaina      T               Leguminos…           1
#> # ℹ 8 more variables: n_participants <int>, total_grams <dbl>,
#> #   total_amount <dbl>, rank <int>, nutrient <chr>, unit <chr>,
#> #   pct_contribution <dbl>, cumulative_pct <dbl>
```
