# Audit Dietary Assessment Datasets for Incomplete or Implausible Records

Performs automated quality-control screening on dietary recall or food
record datasets prior to epidemiological analysis, flagging missing
participant/day IDs, missing/zero/negative/extreme gram quantities (\`\>
1500 g\` per item), unlinked or ambiguous TPCA codes, and implausible
daily observed energy intakes (\`\< 400\` or \`\> 6000 kcal/day\`).

## Usage

``` r
intake_check(
  data,
  id_col = "participant_id",
  day_col = "day",
  code_col = NULL,
  food_col = NULL,
  grams_col = "grams",
  max_portion_g = 1500,
  energy_bounds = c(400, 6000)
)
```

## Arguments

- data:

  A data frame of dietary consumption records.

- id_col:

  Participant identifier column name (default \`"participant_id"\`).

- day_col:

  Day identifier column name (default \`"day"\`).

- code_col:

  Optional TPCA code column name (default \`"food_code"\` if present).

- food_col:

  Optional food name column name (default \`"food_name"\` if present).

- grams_col:

  Quantity in grams column name (default \`"grams"\`).

- max_portion_g:

  Threshold in grams above which a single item occasion is flagged as an
  extreme portion (default \`1500\`).

- energy_bounds:

  Numeric vector \`c(min_kcal, max_kcal)\` for plausible daily energy
  intake screening (default \`c(400, 6000)\`).

## Value

A list with \`\$summary\` (tibble of check counts) and
\`\$flagged_rows\` (tibble of row indices and specific QC flags).

## Examples

``` r
bad_recall <- data.frame(
  participant_id = c("P1", NA, "P2", "P2"),
  day = c(1, 1, 1, 1),
  food_code = c("A 1", "A 1", "INVALID99", "D 1"),
  grams = c(60, 50, 0, 2000)
)
intake_check(bad_recall)$summary
#> # A tibble: 9 × 2
#>   check                                   n_flagged
#>   <chr>                                       <int>
#> 1 Missing participant ID                          1
#> 2 Missing day identifier                          0
#> 3 Missing gram quantity                           0
#> 4 Zero or negative gram quantity                  1
#> 5 Extreme single portion (> 1500 g)               1
#> 6 Unmatched food item                             1
#> 7 Ambiguous food or socioeconomic stratum         0
#> 8 Person-days below 400 kcal                      1
#> 9 Person-days above 6000 kcal                     1
```
