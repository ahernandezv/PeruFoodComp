# Identify Nutritionally Similar Peruvian Foods in Multivariate Space

Computes standardized multivariate distances between a target food and
candidate items in \[tpca2023\] across a user-selected panel of
nutrients.

## Usage

``` r
food_similar(
  food,
  nutrients = c("energy_kcal", "protein", "fat", "carbohydrate_total", "fiber",
    "calcium", "iron", "zinc"),
  n = 10,
  standardize = c("zscore", "robust", "minmax", "none"),
  metric = c("euclidean", "manhattan", "cosine"),
  same_group = FALSE,
  type = c("food", "all", "preparation"),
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

  Number of nearest neighbors to return (default \`10\`).

- standardize:

  Feature scaling method applied across candidate items prior to
  distance calculation: \`"zscore"\` (default, mean 0 / SD 1),
  \`"robust"\` (median / IQR), \`"minmax"\` (\`\[0, 1\]\`), or
  \`"none"\`.

- metric:

  Multivariate distance metric: \`"euclidean"\` (default),
  \`"manhattan"\`, or \`"cosine"\` (\`1 - cosine_similarity\`).

- same_group:

  Logical; if \`TRUE\`, restricts candidates to the same
  \`food_group_code\` as \`food\`. Default \`FALSE\`.

- type:

  Candidate pool: \`"food"\` (default, Groups A–U), \`"all"\`, or
  \`"preparation"\`.

- stratum:

  Optional socioeconomic stratum (\`"A"\`–\`"E"\`) if \`food\` is in
  Group S.

## Value

A tibble of the \`n\` nearest foods ordered by ascending \`distance\`,
including \`similarity_index\` (\`1 / (1 + distance)\`),
\`n_nutrients_compared\`, and per-100 g values of the compared
nutrients.

## Details

\*\*Methodological details & limitations:\*\* - Because nutrients span
heterogeneous units (\`kcal\`, \`g\`, \`mg\`, \`ug\`), standardization
(\`"zscore"\` or \`"robust"\`) prevents high-magnitude components (e.g.,
\`energy_kcal\`, \`potassium\`, \`calcium\`) from dominating trace
micronutrients (\`iron\`, \`zinc\`, \`thiamin\`). - Only nutrients that
are non-missing in the target food are used; candidate records must have
complete observations across those active nutrients. -
\*\*Disclaimer:\*\* Mathematical similarity in nutrient space does
\*\*not\*\* imply clinical, dietetic, bioavailability (e.g., heme vs.
non-heme iron), allergenic, or culinary equivalence.

## Examples

``` r
food_similar("A 1", n = 5)
#> # A tibble: 5 × 20
#>    rank target_record_id record_id food_code food_name_clean     food_group_code
#>   <int> <chr>            <chr>     <chr>     <chr>               <chr>          
#> 1     1 A1               A52       A 52      Quinua blanca (Pun… A              
#> 2     2 A1               A97       A 97      Kiwicha, harina de  A              
#> 3     3 A1               A60       A 60      Quinua rosada (Pun… A              
#> 4     4 A1               A56       A 56      Quinua dulce, blan… A              
#> 5     5 A1               A168      A 168     Avena con quinua, … A              
#> # ℹ 14 more variables: food_group <chr>, distance <dbl>,
#> #   similarity_index <dbl>, metric <chr>, standardization <chr>,
#> #   n_nutrients_compared <int>, energy_kcal <dbl>, protein <dbl>, fat <dbl>,
#> #   carbohydrate_total <dbl>, fiber <dbl>, calcium <dbl>, iron <dbl>,
#> #   zinc <dbl>
food_similar("F 29", nutrients = c("protein", "iron", "zinc"), n = 5, same_group = TRUE)
#> # A tibble: 5 × 15
#>    rank target_record_id record_id food_code food_name_clean     food_group_code
#>   <int> <chr>            <chr>     <chr>     <chr>               <chr>          
#> 1     1 F29              F109      F 109     Cerdo, sangre de, … F              
#> 2     2 F29              F33       F 33      Res, bazo de        F              
#> 3     3 F29              F55       F 55      Relleno             F              
#> 4     4 F29              F87       F 87      Res, bazo de, sanc… F              
#> 5     5 F29              F125      F 125     Pollo, hígado de, … F              
#> # ℹ 9 more variables: food_group <chr>, distance <dbl>, similarity_index <dbl>,
#> #   metric <chr>, standardization <chr>, n_nutrients_compared <int>,
#> #   protein <dbl>, iron <dbl>, zinc <dbl>
```
