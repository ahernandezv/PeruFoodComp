# Plot Stacked Percentage Macronutrient Energy Distribution

Visualizes the percentage share of macronutrient energy (\`Protein\`,
\`Fat\`, \`Carbohydrate\`, \`Dietary fiber\`) computed by
\[food_energy_distribution()\] across one or more foods.

## Usage

``` r
plot_energy(foods, stratum = NULL, lang = c("en", "es"))
```

## Arguments

- foods:

  Character vector of TPCA codes, \`record_id\` keys, or exact names.

- stratum:

  Optional socioeconomic stratum (\`"A"\`–\`"E"\`).

- lang:

  Label language: \`"en"\` (default) or \`"es"\`.

## Value

A \`ggplot\` object.

## Examples

``` r
plot_energy(c("A 1", "D 7", "E 32", "T 2", "U 3"))
```
