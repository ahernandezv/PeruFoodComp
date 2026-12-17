# Plot Nutrient-by-Nutrient Correlation Matrix

Visualizes the pairwise Spearman or Pearson correlation matrix from
\[food_correlation()\] using a diverging accessible blue–white–vermilion
color scale.

## Usage

``` r
plot_correlation(
  nutrients = c("energy_kcal", "water", "protein", "fat", "carbohydrate_total", "fiber",
    "calcium", "phosphorus", "zinc", "iron"),
  method = c("spearman", "pearson"),
  type = c("food", "all", "preparation"),
  groups = NULL,
  lang = c("en", "es")
)
```

## Arguments

- nutrients:

  Optional character vector of at least 2 nutrients.

- method:

  Correlation estimator: \`"spearman"\` (default) or \`"pearson"\`.

- type:

  Record subset: \`"food"\` (default), \`"all"\`, or \`"preparation"\`.

- groups:

  Optional food group codes.

- lang:

  Label language: \`"en"\` (default) or \`"es"\`.

## Value

A \`ggplot\` object.

## Examples

``` r
plot_correlation(c("protein", "fat", "carbohydrate_total", "fiber", "iron", "zinc", "phosphorus"))
```
