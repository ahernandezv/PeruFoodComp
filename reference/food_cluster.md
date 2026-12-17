# Multivariate Clustering of Peruvian Foods by Nutritional Profile

Partitions complete-case foods into \`k\` clusters using standardized
\`k\`-means or Ward's hierarchical clustering (\`"ward.D2"\`), enforcing
non-redundancy screening across input variables.

## Usage

``` r
food_cluster(
  nutrients = c("protein", "fat", "carbohydrate_total", "fiber", "calcium", "iron",
    "zinc"),
  k = 5,
  method = c("kmeans", "ward.D2"),
  scale_method = c("zscore", "log1p_zscore"),
  type = c("food", "all", "preparation"),
  groups = NULL,
  exclude_redundant = TRUE,
  seed = 2023
)
```

## Arguments

- nutrients:

  Character vector of at least 2 nutrients.

- k:

  Integer number of clusters (\`\>= 2\`, default \`5\`).

- method:

  Clustering algorithm: \`"kmeans"\` (default) or \`"ward.D2"\`
  (agglomerative hierarchical clustering).

- scale_method:

  Feature scaling: \`"zscore"\` (default) or \`"log1p_zscore"\`.

- type:

  Record subset: \`"food"\` (default), \`"all"\`, or \`"preparation"\`.

- groups:

  Optional food group codes.

- exclude_redundant:

  Logical; drop deterministically collinear variables (default
  \`TRUE\`).

- seed:

  Integer random seed for reproducible \`k\`-means initialization
  (default \`2023\`).

## Value

A list of class \`"tpca_cluster"\` containing \`\$assignments\` (foods
with \`cluster\` label), \`\$centroids\` (original-scale cluster
nutrient means and cluster sizes), and clustering metadata.

## Examples

``` r
cl <- food_cluster(c("protein", "fat", "carbohydrate_total", "fiber", "iron"), k = 4)
cl$centroids
#> # A tibble: 4 × 7
#>   cluster   n_foods protein   fat carbohydrate_total fiber  iron
#>   <fct>       <int>   <dbl> <dbl>              <dbl> <dbl> <dbl>
#> 1 Cluster_1     346    3.85  1.86              11.7   2.38  1.52
#> 2 Cluster_2      69   17.9   6.69              60.7  22.3  11.7 
#> 3 Cluster_3      33   12.3  63.3                6.09  2.93  2.28
#> 4 Cluster_4     134    9     8.34              66.1   6.31  3.9 
```
