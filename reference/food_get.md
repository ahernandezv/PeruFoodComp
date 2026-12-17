# Consult Peruvian Foods or Preparations by Official TPCA Code

Retrieves records from \[tpca2023\] matching one or more official TPCA
codes (e.g., \`"A 1"\`, \`"A1"\`, \`"F 83"\`, \`"SE 1"\`) or unique
\`record_id\` keys (e.g., \`"SE1_A"\`). Codes are matched
case-insensitively and ignoring internal spaces or leading zeros.

## Usage

``` r
food_get(code, stratum = NULL)
```

## Arguments

- code:

  Non-empty character vector of TPCA food/preparation codes or
  \`record_id\` values.

- stratum:

  Optional character vector of socioeconomic strata (\`"A"\`–\`"E"\`)
  when querying Group S preparations. If \`NULL\`, all available strata
  for a matched Group S preparation code are returned with an
  informative message.

## Value

A tibble of matching rows from \[tpca2023\].

## References

Reyes Garcia et al. (2023). \*Tablas peruanas de composicion de
alimentos\*. INS/MINSA/CENAN.

## Examples

``` r
food_get("A 1")[, c("food_code", "food_name_clean", "energy_kcal", "protein")]
#> # A tibble: 1 × 4
#>   food_code food_name_clean                    energy_kcal protein
#>   <chr>     <chr>                                    <dbl>   <dbl>
#> 1 A 1       Kiwicha, achita o achis o amaranto         351    12.8
food_get(c("A56", "T61", "U54"))[, c("food_code", "food_name_clean", "iron")]
#> # A tibble: 3 × 3
#>   food_code food_name_clean                           iron
#>   <chr>     <chr>                                    <dbl>
#> 1 A 56      Quinua dulce, blanca (Puno)               5.3 
#> 2 T 61      Arveja verde partida, sancochada sin sal  1.61
#> 3 U 54      Papa, chuño negro, harina de             23.0 
food_get("SE 1", stratum = "A")[, c("record_id", "food_name_clean", "stratum", "energy_kcal")]
#> # A tibble: 1 × 4
#>   record_id food_name_clean   stratum energy_kcal
#>   <chr>     <chr>             <chr>         <dbl>
#> 1 SE1_A     Aguadito de pollo A                38
```
