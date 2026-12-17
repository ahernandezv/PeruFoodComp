# Plot Standardized Nutritional Heatmap Across Selected Foods

Renders a Viridis colorblind-safe tile heatmap comparing foods across
multiple nutrients, using column-wise min–max (\`\[0, 1\]\`) or z-score
scaling while overlaying exact per-100 g numeric values in each cell.

## Usage

``` r
plot_heatmap(
  foods,
  nutrients = c("energy_kcal", "protein", "fat", "carbohydrate_total", "fiber",
    "calcium", "iron", "zinc", "vitamin_c"),
  scale_nutrients = TRUE,
  stratum = NULL,
  lang = c("en", "es")
)
```

## Arguments

- foods:

  Character vector of at least 2 TPCA codes, \`record_id\` keys, or
  exact names (or a TPCA tibble).

- nutrients:

  Optional character vector of nutrients.

- scale_nutrients:

  Logical; if \`TRUE\` (default), scales each nutrient column to \`\[0,
  1\]\` for cross-unit color comparability.

- stratum:

  Optional socioeconomic stratum (\`"A"\`–\`"E"\`).

- lang:

  Label language: \`"en"\` (default) or \`"es"\`.

## Value

A \`ggplot\` object.

## Examples

``` r
plot_heatmap(c("A 1", "A 56", "F 29", "T 2", "U 3"))
```
