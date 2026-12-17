# Plot Top Dietary Food Sources of a Nutrient

Visualizes the output of \[intake_sources()\] (or computes it directly
from a \`"tpca_intake"\` object) as a ranked horizontal contribution bar
chart.

## Usage

``` r
plot_sources(x, nutrient = "iron", top_n = 12, lang = c("en", "es"))
```

## Arguments

- x:

  Output tibble from \[intake_sources()\] OR a \`"tpca_intake"\` object
  from \[intake_calculate()\].

- nutrient:

  Nutrient name when \`x\` is a \`"tpca_intake"\` object (default
  \`"iron"\`).

- top_n:

  Maximum number of sources displayed (default \`12\`).

- lang:

  Label language: \`"en"\` (default) or \`"es"\`.

## Value

A \`ggplot\` object.

## Examples

``` r
recall_df <- data.frame(
  participant_id = c("ID01", "ID01", "ID02", "ID02"),
  day = c(1, 1, 1, 1),
  food_code = c("A 1", "F 29", "A 56", "T 2"),
  grams = c(60, 80, 70, 120)
)
plot_sources(intake_calculate(recall_df), nutrient = "iron")
```
