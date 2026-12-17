# Plot PCA Biplot of Peruvian Foods and Nutrient Loadings

Renders a 2D Principal Component biplot (\`PC1\` vs. \`PC2\`) from
\[food_pca()\] colored by food group, with scaled nutrient loading
arrows overlaid.

## Usage

``` r
plot_pca(pca_result = NULL, loadings = TRUE, lang = c("en", "es"))
```

## Arguments

- pca_result:

  Optional \`"tpca_pca"\` object from \[food_pca()\]. If \`NULL\`, runs
  \[food_pca()\] with default parameters.

- loadings:

  Logical; overlay nutrient loading vectors if \`TRUE\` (default).

- lang:

  Label language: \`"en"\` (default) or \`"es"\`.

## Value

A \`ggplot\` object.

## Examples

``` r
plot_pca(food_pca(c("protein", "fat", "carbohydrate_total", "fiber", "iron", "zinc", "calcium")))
```
