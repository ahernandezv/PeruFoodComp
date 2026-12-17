# Plot Food Group Record Counts or Group-Level Nutrient Medians

Displays either the number of validated unique items across the 15 TPCA
groups (\`nutrient = NULL\`) or group-level median nutrient
concentrations when \`nutrient\` is specified.

## Usage

``` r
plot_groups(nutrient = NULL, include_preparations = TRUE, lang = c("en", "es"))
```

## Arguments

- nutrient:

  Optional single nutrient variable name. If \`NULL\` (default), plots
  the number of unique codes per food group.

- include_preparations:

  Logical; include Group S if \`TRUE\` (default).

- lang:

  Label language: \`"en"\` (default) or \`"es"\`.

## Value

A \`ggplot\` object.

## Examples

``` r
plot_groups()

plot_groups("iron", include_preparations = FALSE)
```
