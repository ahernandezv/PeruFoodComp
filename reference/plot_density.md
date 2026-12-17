# Plot Nutrient Distribution Across Peruvian Food Groups

Displays kernel density curves or group-stratified box-and-jitter
distributions of a nutritional component across TPCA food groups.

## Usage

``` r
plot_density(
  nutrient = "protein",
  groups = NULL,
  type = c("food", "all", "preparation"),
  log_scale = FALSE,
  lang = c("en", "es")
)
```

## Arguments

- nutrient:

  Single nutrient variable name (default \`"protein"\`).

- groups:

  Optional food group codes (\`NULL\` plots all groups).

- type:

  Record subset: \`"food"\` (default), \`"all"\`, or \`"preparation"\`.

- log_scale:

  Logical; apply \`log10(x + 1)\` axis scaling for skewed micronutrients
  (default \`FALSE\`).

- lang:

  Label language: \`"en"\` (default) or \`"es"\`.

## Value

A \`ggplot\` object.

## Examples

``` r
plot_density("protein", groups = c("A", "E", "F", "T", "U"))
```
