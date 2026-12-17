# Empirical Percentiles of Nutritional Composition

Computes arbitrary empirical quantiles for selected nutritional
components across Peruvian foods or food groups.

## Usage

``` r
food_percentiles(
  nutrients = NULL,
  probs = c(0.05, 0.1, 0.25, 0.5, 0.75, 0.9, 0.95),
  by_group = FALSE,
  type = c("food", "all", "preparation"),
  groups = NULL
)
```

## Arguments

- nutrients:

  Optional character vector of nutrients (all 22 by default).

- probs:

  Numeric vector of probabilities in \`\[0, 1\]\` (default \`c(0.05,
  0.10, 0.25, 0.50, 0.75, 0.90, 0.95)\`).

- by_group:

  Logical; stratify by food group if \`TRUE\` (default \`FALSE\`).

- type:

  Record subset: \`"food"\` (default), \`"all"\`, or \`"preparation"\`.

- groups:

  Optional food group codes.

## Value

A wide tibble of empirical percentiles per nutrient (and group).

## Examples

``` r
food_percentiles(c("energy_kcal", "protein", "iron", "calcium"))
#> # A tibble: 4 × 10
#>   nutrient    unit  n_valid     p5   p10   p25   p50    p75    p90   p95
#>   <chr>       <chr>   <int>  <dbl> <dbl> <dbl> <dbl>  <dbl>  <dbl> <dbl>
#> 1 energy_kcal kcal     1125 17     27     63   144   330    399    498. 
#> 2 protein     g        1118  0.1    0.5    1.6   7.3  16.3   22.0   25.9
#> 3 iron        mg       1071  0.055  0.16   0.5   1.7   4.37   7.61  12.3
#> 4 calcium     mg        955  5      7     16    41   106    260.   490. 
```
