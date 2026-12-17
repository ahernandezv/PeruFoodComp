# Plot Polar / Radar Multivariate Nutritional Profile

Renders a normalized polar profile (\`\[0, 1\]\` relative to maximum
across compared items) comparing up to 6 Peruvian foods simultaneously
across multiple nutrients using native \`ggplot2::coord_polar()\`.

## Usage

``` r
plot_radar(
  foods,
  nutrients = c("protein", "fat", "carbohydrate_total", "fiber", "calcium", "iron",
    "zinc", "vitamin_c"),
  stratum = NULL,
  lang = c("en", "es")
)
```

## Arguments

- foods:

  Character vector of 1 to 6 TPCA codes, \`record_id\` keys, or exact
  Spanish names.

- nutrients:

  Character vector of at least 3 nutrients.

- stratum:

  Optional socioeconomic stratum (\`"A"\`–\`"E"\`).

- lang:

  Label language: \`"en"\` (default) or \`"es"\`.

## Value

A \`ggplot\` object.

## Examples

``` r
plot_radar(c("A 1", "A 56", "A 3"))
```
