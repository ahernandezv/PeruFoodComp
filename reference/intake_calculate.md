# Estimate Item-Level Nutritional Intake from Dietary Assessment Data

Computes item-level nutrient intakes for 24-hour dietary recalls, food
diaries, dietary surveys, and quantitative FFQs linked to TPCA 2023.
Vectorized joins enable rapid processing of large epidemiological
cohorts.

Explicitly tracks unlinked items, ambiguous strata, and missing nutrient
determinations (\`NA\`), issuing clear warnings whenever missing data
prevent complete nutrient summation.

## Usage

``` r
intake_calculate(
  data,
  id_col = "participant_id",
  day_col = "day",
  code_col = NULL,
  food_col = NULL,
  grams_col = "grams",
  meal_col = NULL,
  freq_col = NULL,
  stratum_col = NULL,
  stratum_strategy = c("error", "mean"),
  nutrients = NULL
)
```

## Arguments

- data:

  A data frame of dietary consumption records (either raw with TPCA
  codes/names or pre-processed by \[food_match()\]).

- id_col:

  Participant identifier column name (default \`"participant_id"\`).

- day_col:

  Recall/record day identifier column name (default \`"day"\`). If
  absent from \`data\`, a single day (\`1L\`) is assumed with an
  informative note.

- code_col:

  Food code or \`record_id\` column name (defaults to
  \`"matched_record_id"\` if produced by \[food_match()\], else
  \`"food_code"\`).

- food_col:

  Optional food name column name (used via \[food_match()\] if
  \`code_col\` is absent).

- grams_col:

  Edible amount consumed in grams column name (default \`"grams"\`).

- meal_col:

  Optional meal occasion column name (e.g., \`"meal"\`).

- freq_col:

  Optional daily consumption frequency multiplier column name for
  quantitative FFQs (e.g., \`0.143\` for once/week; defaults to \`1\`
  per entry).

- stratum_col:

  Optional Group S socioeconomic stratum column name.

- stratum_strategy:

  Action for Group S codes lacking an explicit stratum: \`"error"\`
  (default, leaves ambiguous strata unlinked with warning) or \`"mean"\`
  (uses arithmetic mean across available strata with warning).

- nutrients:

  Optional character vector of nutrients to estimate (all 22 components
  by default).

## Value

A tibble of class \`"tpca_intake"\` containing standardized consumption
columns (\`.participant_id\`, \`.day\`, \`.meal\`, \`.grams_effective\`,
\`.record_id\`, \`.food_group_code\`, \`.food_group\`, \`.linked\`),
scaled nutrient intakes, and audit attributes (\`coverage\`,
\`unlinked_records\`).

## Examples

``` r
recall_df <- data.frame(
  participant_id = c("ID01", "ID01", "ID01", "ID02", "ID02"),
  day = c(1, 1, 2, 1, 1),
  meal = c("Desayuno", "Almuerzo", "Desayuno", "Desayuno", "Almuerzo"),
  food_code = c("A 1", "F 29", "A 56", "U 3", "T 2"),
  grams = c(50, 80, 60, 150, 120)
)
intk <- intake_calculate(recall_df, meal_col = "meal")
head(intk[, c(".participant_id", ".day", "food_code", "energy_kcal", "protein", "iron")])
#> # A tibble: 5 × 6
#>   .participant_id  .day food_code energy_kcal protein   iron
#>   <chr>           <dbl> <chr>           <dbl>   <dbl>  <dbl>
#> 1 ID01                1 A 1             176.     6.4   3.66 
#> 2 ID01                1 F 29             71.2   15.8  41.6  
#> 3 ID01                2 A 56            209.     6.96  3.18 
#> 4 ID02                1 U 3             142.     3     0.645
#> 5 ID02                1 T 2             102      8.52  2.04 
```
