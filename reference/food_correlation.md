# Correlation Analysis Across Nutritional Components

Computes pairwise-complete rank (\`"spearman"\`, default for
right-skewed micronutrient distributions) or linear (\`"pearson"\`)
correlations among nutritional components, automatically screening out
deterministic/collinear duplicates (such as \`energy_kj\` alongside
\`energy_kcal\`) when \`exclude_redundant = TRUE\`.

## Usage

``` r
food_correlation(
  nutrients = NULL,
  method = c("spearman", "pearson"),
  type = c("food", "all", "preparation"),
  groups = NULL,
  exclude_redundant = TRUE
)
```

## Arguments

- nutrients:

  Optional character vector of at least 2 nutrients.

- method:

  Correlation estimator: \`"spearman"\` (default) or \`"pearson"\`.

- type:

  Record subset: \`"food"\` (default), \`"all"\`, or \`"preparation"\`.

- groups:

  Optional food group codes.

- exclude_redundant:

  Logical; if \`TRUE\` (default), removes deterministically redundant
  variables (\`energy_kj\` when \`energy_kcal\` is present;
  \`carbohydrate_total\` when both \`carbohydrate_available\` and
  \`fiber\` are present).

## Value

A list with \`\$matrix\` (correlation matrix), \`\$n_matrix\` (pairwise
complete sample sizes), and \`\$pairs\` (tidy tibble with
\`nutrient_1\`, \`nutrient_2\`, \`r\`, \`n_complete\`, \`p_value\`).

## Examples

``` r
cor_res <- food_correlation(c("protein", "fat", "iron", "zinc", "phosphorus"))
head(cor_res$pairs)
#> # A tibble: 6 × 6
#>   nutrient_1 nutrient_2 method       r n_complete   p_value
#>   <chr>      <chr>      <chr>    <dbl>      <int>     <dbl>
#> 1 zinc       phosphorus spearman 0.818        631 4.57e-153
#> 2 protein    zinc       spearman 0.804        673 7.90e-154
#> 3 protein    phosphorus spearman 0.785        924 5.41e-194
#> 4 iron       zinc       spearman 0.655        665 8.62e- 83
#> 5 iron       phosphorus spearman 0.588        908 1.31e- 85
#> 6 fat        zinc       spearman 0.548        673 4.40e- 54
```
