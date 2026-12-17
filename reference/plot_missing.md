# Plot Missing Data and Analytical Completeness Across Nutrients

Visualizes the proportion of missing (\`NA\`, printed as bullet in TPCA
2023) values across all 22 nutritional components, either overall
(horizontal bar chart) or stratified by food group (completeness
heatmap).

## Usage

``` r
plot_missing(
  by_group = FALSE,
  type = c("all", "food", "preparation"),
  lang = c("en", "es")
)
```

## Arguments

- by_group:

  Logical; if \`FALSE\` (default), plots overall \` nutrient; if
  \`TRUE\`, plots a food-group by nutrient completeness heatmap.

- type:

  Record subset: \`"all"\` (default), \`"food"\`, or \`"preparation"\`.

- lang:

  Label language: \`"en"\` (default) or \`"es"\`.

## Value

A \`ggplot\` object.

## Examples

``` r
plot_missing(type = "food")

plot_missing(by_group = TRUE, type = "all")
```
