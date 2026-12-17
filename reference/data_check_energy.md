# Audit Energy Unit Conversion and Atwater Consistency Across Records

Audits every record in \[tpca2023\] (or \`data\`) for: 1. Agreement
between published \`energy_kj\` and \`round(energy_kcal \* 4.184)\`
(TPCA 2023 p. 7 conversion rule). 2. Agreement between published
\`energy_kcal\` and general Atwater macronutrient energy (\`4 \*
protein + 9 \* fat + 4 \* carbohydrate + \[2 \* fiber\]\`).

## Usage

``` r
data_check_energy(
  data = NULL,
  kj_tol = 2,
  atwater_tol_kcal = 25,
  flagged_only = TRUE
)
```

## Arguments

- data:

  Optional food composition tibble (defaults to \[tpca2023\]).

- kj_tol:

  Tolerance in kJ above which \`\|energy_kj - round(energy_kcal \*
  4.184)\|\` is flagged (default \`2\`).

- atwater_tol_kcal:

  Tolerance in kcal above which divergence from general Atwater is
  flagged (default \`25\`).

- flagged_only:

  Logical; if \`TRUE\` (default), returns only records flagged on at
  least one criterion; \`FALSE\` returns all records.

## Value

A tibble with \`energy_kcal\`, \`energy_kj\`, \`expected_kj\`,
\`kj_diff\`, \`atwater_kcal\`, \`atwater_diff_kcal\`, \`flag_kj\`, and
\`flag_atwater\`.

## Examples

``` r
head(data_check_energy())
#> # A tibble: 6 × 13
#>   record_id food_code food_name_clean       food_group_code pdf_page energy_kcal
#>   <chr>     <chr>     <chr>                 <chr>              <int>       <dbl>
#> 1 A93       A 93      Hiwicto marfil oscuro A                     22         368
#> 2 A94       A 94      Hiwicto negro         A                     22         365
#> 3 A95       A 95      Kara ceniza o kala    A                     22         367
#> 4 A96       A 96      Kara color pajizo     A                     22         366
#> 5 A162      A 162     Avena cañihua, hojue… A                     27         347
#> 6 A163      A 163     Avena con chía, hoju… A                     27         381
#> # ℹ 7 more variables: energy_kj <dbl>, expected_kj <dbl>, kj_diff <dbl>,
#> #   atwater_kcal <dbl>, atwater_diff_kcal <dbl>, flag_kj <lgl>,
#> #   flag_atwater <lgl>
```
