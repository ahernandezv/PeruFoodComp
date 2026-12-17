# Plot Side-by-Side Nutritional Comparison of Multiple Foods

Generates a faceted grouped bar chart comparing two or more Peruvian
foods across selected nutrients on a weight (\`"100g"\`, \`"grams"\`) or
isoenergetic (\`"100kcal"\`, \`"1000kcal"\`) basis.

## Usage

``` r
plot_compare(
  foods,
  nutrients = c("protein", "fat", "carbohydrate_total", "fiber", "calcium", "iron"),
  basis = c("100g", "grams", "100kcal", "1000kcal"),
  grams = 100,
  stratum = NULL,
  lang = c("en", "es")
)
```

## Arguments

- foods:

  Character vector of at least 2 TPCA codes, \`record_id\` keys, or
  exact names.

- nutrients:

  Character vector of nutrients to compare.

- basis:

  Comparison basis: \`"100g"\` (default), \`"grams"\`, \`"100kcal"\`, or
  \`"1000kcal"\`.

- grams:

  Edible weight when \`basis = "grams"\` (default \`100\`).

- stratum:

  Optional socioeconomic stratum (\`"A"\`–\`"E"\`).

- lang:

  Label language: \`"en"\` (default) or \`"es"\`.

## Value

A \`ggplot\` object.

## Examples

``` r
plot_compare(c("A 1", "A 56", "A 3"), nutrients = c("protein", "fiber", "iron", "calcium"))
#> Warning: Removed 1 row containing missing values or values outside the scale range
#> (`geom_col()`).
```
