# Quantify Dietary Consumption by TPCA Food Groups

Summarizes grams consumed, energy intake (\`energy_kcal\`), and
percentage share of total grams and energy by TPCA 2023 food group
(\`A\`–\`U\`, \`S\`).

## Usage

``` r
intake_groups(intake, by = c("sample", "person_day", "person"))
```

## Arguments

- intake:

  A \`"tpca_intake"\` object from \[intake_calculate()\].

- by:

  Aggregation level: \`"sample"\` (default, overall food-group shares
  across the dataset), \`"person_day"\`, or \`"person"\`.

## Value

A tibble of consumption amounts and \`

## Examples

``` r
recall_df <- data.frame(
  participant_id = c("ID01", "ID01", "ID02"),
  day = c(1, 1, 1),
  food_code = c("A 1", "F 29", "U 3"),
  grams = c(60, 100, 180)
)
intake_groups(intake_calculate(recall_df))
#> # A tibble: 3 × 7
#>   food_group_code food_group    n_records grams pct_grams energy_kcal pct_energy
#>   <chr>           <chr>             <int> <dbl>     <dbl>       <dbl>      <dbl>
#> 1 A               Cereales y d…         1    60      17.6        211.       44.8
#> 2 U               Tubérculos, …         1   180      52.9        171        36.3
#> 3 F               Carnes y der…         1   100      29.4         89        18.9
```
