# Evaluate Food Linkage and Nutrient Analytical Coverage in Dietary Data

Computes linkage coverage (\` cleanly vs. ambiguous or unmatched) and
nutrient completeness (\` records and grams with non-missing values in
TPCA 2023) for an output of \[food_match()\] or \[intake_calculate()\].

## Usage

``` r
intake_coverage(x, grams_col = "grams", nutrients = NULL)
```

## Arguments

- x:

  Output tibble from \[food_match()\] or \[intake_calculate()\].

- grams_col:

  Optional grams column name when \`x\` comes from \[food_match()\]
  (default \`"grams"\` if present).

- nutrients:

  Optional character vector of nutrients to evaluate.

## Value

A list with \`\$linkage_coverage\` (by match status) and
\`\$nutrient_coverage\` (per nutritional component across linked
records).

## Examples

``` r
recall_df <- data.frame(
  participant_id = c("ID01", "ID01", "ID02"),
  day = c(1, 1, 1),
  food_code = c("A 1", "SE 1", "UNKNOWN"),
  grams = c(60, 250, 40)
)
cov <- intake_coverage(food_match(recall_df))
cov$linkage_coverage
#> # A tibble: 3 × 5
#>   match_status      n_records pct_records grams pct_grams
#>   <chr>                 <int>       <dbl> <dbl>     <dbl>
#> 1 ambiguous_stratum         1        33.3   250      71.4
#> 2 exact_code                1        33.3    60      17.1
#> 3 unmatched                 1        33.3    40      11.4
```
