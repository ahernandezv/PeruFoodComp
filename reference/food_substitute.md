# Propose Candidate Nutritional Alternatives by Multivariate Profile Similarity

Identifies candidate food alternatives with similar multivariate
nutrient profiles within an optional food-group and caloric-tolerance
window.

## Usage

``` r
food_substitute(
  food,
  nutrients = c("energy_kcal", "protein", "fat", "carbohydrate_total", "iron", "calcium"),
  n = 5,
  same_group = TRUE,
  max_energy_diff_pct = 35,
  standardize = c("zscore", "robust", "minmax", "none"),
  metric = c("euclidean", "manhattan", "cosine"),
  stratum = NULL
)
```

## Arguments

- food:

  Single TPCA code, \`record_id\`, or exact Spanish food name.

- nutrients:

  Character vector of at least 2 nutrients defining the comparison
  profile. Defaults to a non-redundant 8-nutrient profile
  (\`energy_kcal\`, \`protein\`, \`fat\`, \`carbohydrate_total\`,
  \`fiber\`, \`calcium\`, \`iron\`, \`zinc\`).

- n:

  Number of candidate alternatives to return (default \`5\`).

- same_group:

  Logical; defaults to \`TRUE\` so proposed alternatives belong to the
  same culinary/botanical TPCA food group unless overridden.

- max_energy_diff_pct:

  Optional positive percentage (default \`35\`); restricts candidates to
  within \`+/- max_energy_diff_pct\` food's \`energy_kcal\` (\`NULL\`
  disables the caloric window).

- standardize:

  Feature scaling method applied across candidate items prior to
  distance calculation: \`"zscore"\` (default, mean 0 / SD 1),
  \`"robust"\` (median / IQR), \`"minmax"\` (\`\[0, 1\]\`), or
  \`"none"\`.

- metric:

  Multivariate distance metric: \`"euclidean"\` (default),
  \`"manhattan"\`, or \`"cosine"\` (\`1 - cosine_similarity\`).

- stratum:

  Optional socioeconomic stratum (\`"A"\`–\`"E"\`) if \`food\` is in
  Group S.

## Value

A tibble of candidate alternatives ordered by ascending standardized
distance, with \`energy_diff_pct\` and an explicit
non-clinical-equivalence note column \`dietetic_disclaimer\`.

## Details

\*\*Important limitation:\*\* Proposed alternatives represent
exploratory compositional proximity per 100 g in TPCA 2023 and must
\*\*not\*\* be interpreted as clinical, therapeutic, allergenic, or
culinary substitutes without professional nutritional judgment.

## Examples

``` r
food_substitute("A 56", n = 5)
#> # A tibble: 5 × 20
#>    rank target_record_id record_id food_code food_name_clean     food_group_code
#>   <int> <chr>            <chr>     <chr>     <chr>               <chr>          
#> 1     1 A56              A60       A 60      Quinua rosada (Pun… A              
#> 2     2 A56              A55       A 55      Quinua dulce, blan… A              
#> 3     3 A56              A57       A 57      Quinua dulce, rosa… A              
#> 4     4 A56              A52       A 52      Quinua blanca (Pun… A              
#> 5     5 A56              A95       A 95      Kara ceniza o kala  A              
#> # ℹ 14 more variables: food_group <chr>, distance <dbl>,
#> #   similarity_index <dbl>, metric <chr>, standardization <chr>,
#> #   n_nutrients_compared <int>, energy_kcal <dbl>, protein <dbl>, fat <dbl>,
#> #   carbohydrate_total <dbl>, iron <dbl>, calcium <dbl>, energy_diff_pct <dbl>,
#> #   dietetic_disclaimer <chr>
```
