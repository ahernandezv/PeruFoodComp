# Principal Component Analysis (PCA) of Peruvian Food Composition Profiles

Performs standardized Principal Component Analysis (\`stats::prcomp()\`)
on complete cases across selected nutrients, enforcing methodological
checks against collinear/redundant nutrient definitions (e.g.,
\`energy_kcal\` + \`energy_kj\`, carbohydrate sum identities, and 100 g
proximate closure) and offering optional \`log1p\` transformation before
z-score scaling to stabilize right-skewed micronutrients.

## Usage

``` r
food_pca(
  nutrients = c("protein", "fat", "carbohydrate_total", "fiber", "calcium", "phosphorus",
    "zinc", "iron", "thiamin", "riboflavin", "niacin", "vitamin_c"),
  type = c("food", "all", "preparation"),
  groups = NULL,
  scale_method = c("zscore", "log1p_zscore"),
  exclude_redundant = TRUE
)
```

## Arguments

- nutrients:

  Character vector of nutrients (defaults to a balanced 10-component
  macro/micronutrient panel).

- type:

  Record subset: \`"food"\` (default), \`"all"\`, or \`"preparation"\`.

- groups:

  Optional food group codes.

- scale_method:

  Scaling transformation: \`"zscore"\` (default, centered and SD-scaled)
  or \`"log1p_zscore"\` (\`log(1 + x)\` followed by z-score scaling).

- exclude_redundant:

  Logical; if \`TRUE\` (default), automatically drops deterministically
  collinear variables before SVD.

## Value

An S3 list of class \`"tpca_pca"\` containing: - \`variance\`: Tibble of
eigenvalues, \` - \`loadings\`: Tibble of variable loadings across
principal components. - \`scores\`: Tibble of food metadata joined with
\`PC1\`..\`PCk\` scores. - \`n_complete\`, \`n_excluded_missing\`,
\`nutrients_used\`, \`scale_method\`, and \`prcomp_obj\`.

## Examples

``` r
pca_out <- food_pca(c("protein", "fat", "carbohydrate_total", "fiber",
                      "calcium", "iron", "zinc", "phosphorus"))
pca_out$variance
#> # A tibble: 8 × 5
#>   component    sd eigenvalue pct_variance cumulative_pct
#>   <chr>     <dbl>      <dbl>        <dbl>          <dbl>
#> 1 PC1       1.93       3.73         46.7            46.7
#> 2 PC2       1.11       1.22         15.3            61.9
#> 3 PC3       1.04       1.08         13.5            75.5
#> 4 PC4       0.868      0.754         9.43           84.9
#> 5 PC5       0.648      0.420         5.25           90.1
#> 6 PC6       0.622      0.387         4.84           95.0
#> 7 PC7       0.476      0.227         2.84           97.8
#> 8 PC8       0.419      0.176         2.19          100  
```
