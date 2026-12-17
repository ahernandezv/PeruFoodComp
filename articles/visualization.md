# 7. Food Composition Visualization

## Publication-Ready `ggplot2` Visualizations

All twelve `plot_*()` functions in `PeruFoodComp` return standard
`ggplot2` objects styled with
[`theme_tpca()`](../reference/theme_tpca.md), colorblind-accessible
Okabe-Ito and Viridis palettes, explicit measurement units, and
automatic bibliographic captions attributing the *Tablas Peruanas de
Composición de Alimentos 2023* (INS/MINSA/CENAN).

``` r

library(PeruFoodComp)
```

### 1. Single-Food Profile and Macronutrient Energy Share

``` r

plot_food("A 1", grams = 100)
```

![](visualization_files/figure-html/unnamed-chunk-3-1.png)

``` r

plot_energy(c("A 1", "A 56", "D 7", "E 32", "T 2", "U 3"))
```

![](visualization_files/figure-html/unnamed-chunk-3-2.png)

### 2. Multi-Food Comparison, Heatmap, and Polar Profile

``` r

andean_foods <- c("A 1", "A 56", "F 29", "T 2", "U 3")
plot_compare(andean_foods, nutrients = c("protein", "fiber", "iron", "calcium"))
#> Warning: Removed 1 row containing missing values or values outside the scale range
#> (`geom_col()`).
```

![](visualization_files/figure-html/unnamed-chunk-4-1.png)

``` r

plot_heatmap(andean_foods)
```

![](visualization_files/figure-html/unnamed-chunk-4-2.png)

``` r

plot_radar(c("A 1", "A 56", "A 3"))
```

![](visualization_files/figure-html/unnamed-chunk-4-3.png)

### 3. Rankings, Group Distributions, Correlations, and PCA Biplots

``` r

plot_rank("iron", n = 10, type = "food")
```

![](visualization_files/figure-html/unnamed-chunk-5-1.png)

``` r

plot_density("protein", groups = c("A", "E", "F", "T", "U"))
```

![](visualization_files/figure-html/unnamed-chunk-5-2.png)

``` r

plot_correlation(c("protein", "fat", "carbohydrate_total", "fiber", "calcium", "phosphorus", "zinc", "iron"))
```

![](visualization_files/figure-html/unnamed-chunk-5-3.png)

``` r

plot_pca(food_pca(c("protein", "fat", "carbohydrate_total", "fiber", "calcium", "phosphorus", "zinc", "iron")))
```

![](visualization_files/figure-html/unnamed-chunk-5-4.png)

*Data Source: Tablas Peruanas de Composición de Alimentos 2023
(INS/MINSA/CENAN).*
