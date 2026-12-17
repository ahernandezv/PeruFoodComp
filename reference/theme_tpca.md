# Publication-Ready ggplot2 Theme for PeruFoodComp

Clean academic \`ggplot2\` theme with legible typography, subtle
reference gridlines, and clear attribution caption formatting.

## Usage

``` r
theme_tpca(base_size = 11)
```

## Arguments

- base_size:

  Base font size in points (default \`11\`).

## Value

A \`ggplot2\` theme object.

## Examples

``` r
ggplot2::ggplot(tpca_groups, ggplot2::aes(food_group_code, n_unique_codes)) +
  ggplot2::geom_col() +
  theme_tpca()
```
