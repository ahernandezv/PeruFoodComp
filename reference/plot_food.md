# Plot Nutritional Profile of a Single Peruvian Food

Creates a faceted horizontal bar chart displaying the macronutrient and
micronutrient profile of a food or preparation at a specified edible
gram weight, grouped by measurement unit (\`g\`, \`mg\`, \`ug\`) so
heterogeneous scales remain visually interpretable.

## Usage

``` r
plot_food(
  food,
  nutrients = NULL,
  grams = 100,
  stratum = NULL,
  lang = c("en", "es")
)
```

## Arguments

- food:

  Single TPCA code, \`record_id\`, or exact Spanish food name.

- nutrients:

  Optional character vector of nutrients to display.

- grams:

  Edible quantity in grams (default \`100\`).

- stratum:

  Optional socioeconomic stratum (\`"A"\`–\`"E"\`) for Group S.

- lang:

  Label language: \`"en"\` (default) or \`"es"\`.

## Value

A customizable \`ggplot\` object.

## Examples

``` r
plot_food("A 1", grams = 100)
```
