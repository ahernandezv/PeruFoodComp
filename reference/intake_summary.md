# Summarize Observed Dietary Intake by Participant-Day, Participant, or Meal

Aggregates item-level nutrient intakes from \[intake_calculate()\] to
participant-day (\`"person_day"\`), within-person multi-day average
(\`"person"\`), eating occasion (\`"meal"\`), or unweighted sample
summary (\`"sample"\`).

Never hides missing nutrient values: reports \`n_items\`,
\`n_unlinked_items\`, and per-nutrient missing item counts
(\`n_missing\_\<nutrient\>\`), issuing an explicit warning whenever
incomplete food composition records or unlinked foods affect totals.

## Usage

``` r
intake_summary(
  intake,
  by = c("person_day", "person", "meal", "sample"),
  nutrients = NULL
)
```

## Arguments

- intake:

  A \`"tpca_intake"\` tibble produced by \[intake_calculate()\].

- by:

  Aggregation level: \`"person_day"\` (default), \`"person"\`
  (arithmetic mean of observed recall days per participant – represents
  \*\*observed multi-day average\*\*, \*not\* shrinkage-adjusted usual
  intake), \`"meal"\`, or \`"sample"\` (unweighted descriptive
  statistics across participant means).

- nutrients:

  Optional subset of nutrients to summarize.

## Value

A summary tibble with coverage diagnostics and observed nutrient totals.

## Details

\*\*Epidemiological caveats:\*\* 1. Sums across consumed items represent
\*\*observed intake\*\* on recall days. Estimating \*\*usual intake\*\*
distributions (removing within-person day-to-day variance) requires
specialized measurement-error models (e.g., NCI or ISU methods) with
replicate 24-hour recalls. 2. When \`by = "sample"\`, descriptive
statistics are unweighted sample summaries and must \*\*not\*\* be
interpreted as nationally or regionally representative population
estimates unless complex survey weights, strata, and primary sampling
units are incorporated externally (e.g., via \`survey\`).

## Examples

``` r
recall_df <- data.frame(
  participant_id = c("ID01", "ID01", "ID01", "ID02"),
  day = c(1, 1, 2, 1),
  food_code = c("A 1", "F 29", "A 56", "U 3"),
  grams = c(60, 80, 70, 200)
)
intk <- intake_calculate(recall_df)
suppressWarnings(intake_summary(intk, by = "person_day")[, 1:10])
#> # A tibble: 3 × 10
#>   participant_id   day n_items n_linked_items n_unlinked_items
#>   <chr>          <dbl>   <int>          <int>            <int>
#> 1 ID01               1       2              2                0
#> 2 ID01               2       1              1                0
#> 3 ID02               1       1              1                0
#> # ℹ 5 more variables: n_any_nutrient_missing <int>, total_grams <dbl>,
#> #   energy_kcal <dbl>, energy_kj <dbl>, water <dbl>
```
