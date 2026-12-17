# Validate Nutritional Internal Consistency of Food Composition Data

Executes transparent, reproducible internal consistency checks on
\[tpca2023\] (or a custom subset): 1. Negative values in any nutritional
component. 2. Individual proximate components (\`water\`, \`protein\`,
\`fat\`, \`carbohydrate_total\`, \`fiber\`, \`ash\`) exceeding \`100
g/100 g\`. 3. Proximate mass-balance sum deviating from \`100 g\` by
more than \`prox_tol\` g. 4. Available carbohydrates exceeding total
carbohydrates (\`\> 0.05 g\`). 5. Carbohydrate mass-balance difference
\`\|avail - (total - fiber)\| \> carb_tol\`. 6. Energy unit conversion
discrepancy \`\|energy_kj - round(energy_kcal \* 4.184)\| \>
energy_kj_tol\`.

## Usage

``` r
data_validate(data = NULL, prox_tol = 5, energy_kj_tol = 2, carb_tol = 0.2)
```

## Arguments

- data:

  Optional food composition tibble (defaults to \[tpca2023\]).

- prox_tol:

  Tolerance in grams around \`100 g\` for proximate sum check (default
  \`5\`).

- energy_kj_tol:

  Tolerance in kJ for \`kcal \* 4.184\` check (default \`2\`).

- carb_tol:

  Tolerance in grams for \`total - fiber\` vs. \`available\` check
  (default \`0.2\`).

## Value

A list with \`\$summary\` (counts by validation rule) and \`\$issues\`
(record-level flagged anomalies with \`record_id\`, \`food_code\`,
\`pdf_page\`, \`rule\`, and \`detail\`).

## Examples

``` r
val <- data_validate()
val$summary
#> # A tibble: 6 × 3
#>   rule                           n_flagged n_evaluated_records
#>   <chr>                              <int>               <int>
#> 1 negative_value                         0                2228
#> 2 proximate_gt_100g                      0                2228
#> 3 proximate_sum_deviation              807                2228
#> 4 available_cho_exceeds_total            2                2228
#> 5 carbohydrate_balance_deviation       280                2228
#> 6 energy_kcal_kj_deviation              55                2228
```
