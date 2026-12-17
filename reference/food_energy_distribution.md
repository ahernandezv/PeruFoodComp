# Percentage Macronutrient Energy Distribution

Computes the percentage contribution of protein, fat, carbohydrates, and
(optionally) dietary fiber to macronutrient-derived energy (using
general Atwater factors 4–9–4–\[2\] kcal/g), while also reporting the
ratio of Atwater macronutrient energy to official published
\`energy_kcal\`.

## Usage

``` r
food_energy_distribution(
  food,
  use_available_cho = TRUE,
  include_fiber = TRUE,
  stratum = NULL
)
```

## Arguments

- food:

  Character vector of TPCA codes, \`record_id\` keys, exact names, or a
  TPCA tibble.

- use_available_cho:

  Logical; if \`TRUE\` (default), uses \`carbohydrate_available\`
  whenever available (falling back to \`carbohydrate_total\` when
  \`carbohydrate_available\` is \`NA\`, matching TPCA 2023 p. 7).

- include_fiber:

  Logical; if \`TRUE\` (default), attributes \`2 kcal/g\` to \`fiber\`
  when available carbohydrates and fiber are both reported.

- stratum:

  Optional socioeconomic stratum (\`"A"\`–\`"E"\`) for Group S.

## Value

A tibble with \`reported_energy_kcal\`, \`atwater_energy_kcal\`,
\`protein_kcal\`, \`fat_kcal\`, \`carbohydrate_kcal\`, \`fiber_kcal\`,
\`pct_protein\`, \`pct_fat\`, \`pct_carbohydrate\`, \`pct_fiber\`, and
\`carbohydrate_basis\`.

## Details

Percentages (\`pct_protein\`, \`pct_fat\`, \`pct_carbohydrate\`,
\`pct_fiber\`) are normalized to sum to 100 never exceed 100

## Examples

``` r
food_energy_distribution(c("A 1", "D 7", "E 32", "T 2"))
#> # A tibble: 4 × 14
#>   record_id food_code food_name_clean   reported_energy_kcal atwater_energy_kcal
#>   <chr>     <chr>     <chr>                            <dbl>               <dbl>
#> 1 A1        A 1       Kiwicha, achita …                  351               368. 
#> 2 D7        D 7       Aceite vegetal d…                  884               900  
#> 3 E32       E 32      Pescado bonito, …                  184               175. 
#> 4 T2        T 2       Arveja, fresca s…                   85                98.8
#> # ℹ 9 more variables: protein_kcal <dbl>, fat_kcal <dbl>,
#> #   carbohydrate_kcal <dbl>, fiber_kcal <dbl>, pct_protein <dbl>,
#> #   pct_fat <dbl>, pct_carbohydrate <dbl>, pct_fiber <dbl>,
#> #   carbohydrate_basis <chr>
```
