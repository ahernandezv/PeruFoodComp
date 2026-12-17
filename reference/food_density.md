# Calculate Isoenergetic Nutrient Density

Computes nutrient density expressed per \`per_kcal\` kilocalories
(typically \`100\` or \`1000\` kcal) from published \`energy_kcal\` and
nutrient profiles: \\D_X = (X\_{100} / \mathrm{energy\\kcal}) \times
E\_{\mathrm{ref}}\\.

## Usage

``` r
food_density(food, per_kcal = 100, nutrients = NULL, stratum = NULL)
```

## Arguments

- food:

  Character vector of TPCA codes, \`record_id\` keys, exact names, or a
  TPCA tibble.

- per_kcal:

  Positive reference energy in kilocalories (default \`100\`; commonly
  \`100\` or \`1000\`).

- nutrients:

  Optional character vector of nutrients (defaults to all 20 non-energy
  nutrients).

- stratum:

  Optional socioeconomic stratum (\`"A"\`–\`"E"\`) for Group S.

## Value

A tibble with identifiers, \`reported_energy_kcal\`, \`per_kcal\`, and
nutrient densities per \`per_kcal\` kilocalories.

## Examples

``` r
food_density(c("A 1", "F 29", "B 1"), per_kcal = 100,
             nutrients = c("protein", "iron", "calcium", "vitamin_c"))
#> # A tibble: 3 × 10
#>   record_id food_code food_name_clean       food_group_code reported_energy_kcal
#>   <chr>     <chr>     <chr>                 <chr>                          <dbl>
#> 1 A1        A 1       Kiwicha, achita o ac… A                                351
#> 2 F29       F 29      Pollo, sangre de, sa… F                                 89
#> 3 B1        B 1       Acelga, hojas de, si… B                                  8
#> # ℹ 5 more variables: per_kcal <dbl>, protein <dbl>, iron <dbl>, calcium <dbl>,
#> #   vitamin_c <dbl>
```
