# Plot Top- or Bottom-Ranked Peruvian Foods for a Target Nutrient

Renders a horizontal Cleveland/bar ranking chart of the highest (or
lowest) Peruvian food sources of a specified nutrient, color-coded by
TPCA food group.

## Usage

``` r
plot_rank(
  nutrient = "iron",
  n = 15,
  groups = NULL,
  type = c("food", "all", "preparation"),
  basis = c("100g", "100kcal", "1000kcal"),
  decreasing = TRUE,
  lang = c("en", "es")
)
```

## Arguments

- nutrient:

  Single nutrient variable name (e.g., \`"iron"\`, \`"protein"\`,
  \`"vitamin_c"\`).

- n:

  Number of foods to display (default \`15\`).

- groups:

  Optional character vector of food group codes (\`"A"\`–\`"U"\`,
  \`"S"\`).

- type:

  Record type filter: \`"food"\` (default, Groups A–U), \`"all"\`, or
  \`"preparation"\`.

- basis:

  Ranking basis: \`"100g"\` (default), \`"100kcal"\`, or \`"1000kcal"\`.

- decreasing:

  Logical; \`TRUE\` (default) ranks highest-to-lowest, \`FALSE\`
  lowest-to-highest.

- lang:

  Label language: \`"en"\` (default) or \`"es"\`.

## Value

A \`ggplot\` object.

## Examples

``` r
plot_rank("iron", n = 12, type = "food")
```
