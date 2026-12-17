# Calculate and Contrast Reported vs. Factor-Estimated Food Energy

Computes energy contribution in kilocalories (\`kcal\`) and kilojoules
(\`kJ\`) for a given edible amount in grams, explicitly differentiating
between: 1. \*\*Official table energy\*\* (\`reported_kcal\`,
\`reported_kj\`) published in TPCA 2023. 2. \*\*General Atwater
estimated energy\*\* (\`atwater_general_kcal\`, \`atwater_general_kj\`),
following the official TPCA 2023 methodology (PDF p. 7): using
\`carbohydrate_available\` (+ optional fermentable dietary fiber at 2
kcal/g) when dietary fiber is reported, or \`carbohydrate_total\` when
dietary fiber is unreported. 3. \*\*Specific Atwater estimated
energy\*\* when custom conversion factors from \[tpca_atwater\] are
supplied via \`specific_factors\`.

## Usage

``` r
food_energy(
  food,
  grams = 100,
  include_fiber = TRUE,
  specific_factors = NULL,
  stratum = NULL
)
```

## Arguments

- food:

  Character vector of TPCA codes, \`record_id\` keys, or exact names.

- grams:

  Non-negative edible weight in grams (default \`100\`).

- include_fiber:

  Logical; if \`TRUE\` (default), adds \`2 kcal/g\` (\`8.368 kJ/g\`) for
  dietary fiber when \`carbohydrate_available\` and \`fiber\` are both
  present (FAO Food and Nutrition Paper No. 77, 2005). If \`FALSE\`,
  computes \`4 \* protein + 9 \* fat + 4 \* carbohydrate_used\`.

- specific_factors:

  Optional named numeric vector \`c(protein = ..., fat = ...,
  carbohydrate = ...)\` in kcal/g (see \[tpca_atwater\]) to compute
  specific Atwater energy.

- stratum:

  Optional socioeconomic stratum (\`"A"\`–\`"E"\`) for Group S.

## Value

A tibble comparing reported energy (\`reported_kcal\`, \`reported_kj\`,
\`expected_kj_from_kcal\`) with factor-estimated energy
(\`atwater_general_kcal\`, \`atwater_general_kj\`,
\`carbohydrate_basis_used\`, \`diff_reported_vs_atwater_kcal\`, and
optional \`atwater_specific_kcal\`).

## References

\- Reyes Garcia et al. (2023). \*Tablas peruanas de composicion de
alimentos\*, pp. 7–8. - FAO (2005). \*Food Energy: Methods of Analysis
and Conversion Factors\*. FAO Food and Nutrition Paper No. 77. Rome.

## Examples

``` r
food_energy(c("A 1", "A 56", "F 83"), grams = 100)
#> # A tibble: 3 × 11
#>   record_id food_code food_name_clean            grams reported_kcal reported_kj
#>   <chr>     <chr>     <chr>                      <dbl>         <dbl>       <dbl>
#> 1 A1        A 1       Kiwicha, achita o achis o…   100           351        1469
#> 2 A56       A 56      Quinua dulce, blanca (Pun…   100           349        1459
#> 3 F83       F 83      Pollo, pechuga de, sin pi…   100           201         841
#> # ℹ 5 more variables: expected_kj_from_kcal <dbl>, atwater_general_kcal <dbl>,
#> #   atwater_general_kj <dbl>, carbohydrate_basis_used <chr>,
#> #   diff_reported_vs_atwater_kcal <dbl>
# Using specific Atwater factors for white polished rice (Table 4: 3.82, 8.37, 4.16)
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
