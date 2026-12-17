# Calculate Nutritional Composition Across Edible Quantities and Energy Bases

Scales validated per-100 g nutrient values from \[tpca2023\] to any
edible quantity in grams, user-defined portion weight, or isoenergetic
basis (\`100 kcal\` or \`1000 kcal\`). Missing values (\`NA\`) remain
\`NA\` and are never imputed as zero.

## Usage

``` r
food_calculate(
  food,
  grams = 100,
  basis = c("grams", "100g", "portion", "100kcal", "1000kcal"),
  portion_g = NULL,
  nutrients = NULL,
  stratum = NULL,
  aggregate_strata = FALSE
)
```

## Arguments

- food:

  Character vector of TPCA codes (e.g., \`"A 1"\`, \`"F 29"\`),
  \`record_id\` keys (\`"SE1_A"\`), exact Spanish food names, or a
  tibble subset of \[tpca2023\].

- grams:

  Numeric vector of edible weights in grams (recycled if length 1). Used
  when \`basis = "grams"\` (default \`100\`). Must be non-negative
  (\`\>= 0\`).

- basis:

  Calculation basis: \`"grams"\` (default, scales by \`grams / 100\`),
  \`"100g"\` (fixes reference at 100 g), \`"portion"\` (scales by
  \`portion_g / 100\`), \`"100kcal"\` (nutrient density per 100 kcal
  reported), or \`"1000kcal"\` (nutrient density per 1,000 kcal
  reported).

- portion_g:

  Numeric portion size in grams (required when \`basis = "portion"\`,
  must be \`\> 0\`).

- nutrients:

  Optional character vector of nutrient names to return (all 22
  components by default).

- stratum:

  Optional socioeconomic stratum (\`"A"\`–\`"E"\`) for Group S
  preparations.

- aggregate_strata:

  Logical; if \`TRUE\`, averages across available strata when a
  multi-stratum Group S preparation code is supplied without
  \`stratum\`.

## Value

A tibble containing food identifiers, \`basis\`, \`reference_amount\`,
\`scaling_factor\`, and scaled nutrient columns.

## Details

Scaling formula for nutrient \\X\_{100}\\ (published per 100 g edible
portion): - Weight basis (\`"grams"\`, \`"100g"\`, \`"portion"\`): \\X_w
= X\_{100} \times (w / 100)\\, where \\w\\ is edible weight in g. -
Isoenergetic basis (\`"100kcal"\`, \`"1000kcal"\`): \\X_E = X\_{100}
\times (E\_{\mathrm{ref}} / \mathrm{energy\\kcal})\\. If \`energy_kcal\`
is \`0\` or \`NA\`, isoenergetic values return \`NA_real\_\` with a
warning.

## References

Reyes Garcia et al. (2023). \*Tablas peruanas de composicion de
alimentos\*. INS/MINSA/CENAN.

## Examples

``` r
food_calculate("A 1", grams = 60)[, c("food_code", "food_name_clean", "reference_amount",
                                      "energy_kcal", "protein", "iron")]
#> # A tibble: 1 × 6
#>   food_code food_name_clean           reference_amount energy_kcal protein  iron
#>   <chr>     <chr>                                <dbl>       <dbl>   <dbl> <dbl>
#> 1 A 1       Kiwicha, achita o achis …               60        211.    7.68  4.39
food_calculate(c("A 56", "F 29"), basis = "100kcal", nutrients = c("protein", "iron", "zinc"))
#> # A tibble: 2 × 12
#>   record_id food_code food_name_clean   food_group_code food_group stratum basis
#>   <chr>     <chr>     <chr>             <chr>           <chr>      <chr>   <chr>
#> 1 A56       A 56      Quinua dulce, bl… A               Cereales … NA      100 …
#> 2 F29       F 29      Pollo, sangre de… F               Carnes y … NA      100 …
#> # ℹ 5 more variables: reference_amount <dbl>, scaling_factor <dbl>,
#> #   protein <dbl>, iron <dbl>, zinc <dbl>
```
