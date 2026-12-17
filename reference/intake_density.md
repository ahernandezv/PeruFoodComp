# Estimate Dietary Nutrient Density per 1,000 kcal

Computes energy-adjusted dietary nutrient density (Willett nutrient
density method, typically per \`1000 kcal\` of observed dietary energy
intake) at the participant-day or participant level.

## Usage

``` r
intake_density(
  intake,
  per_kcal = 1000,
  by = c("person_day", "person"),
  nutrients = NULL
)
```

## Arguments

- intake:

  A \`"tpca_intake"\` object from \[intake_calculate()\].

- per_kcal:

  Reference dietary energy in kcal (default \`1000\`).

- by:

  Aggregation level: \`"person_day"\` (default) or \`"person"\`.

- nutrients:

  Optional character vector of non-energy nutrients.

## Value

A tibble of dietary energy and nutrient densities per \`per_kcal\` kcal.

## Examples

``` r
recall_df <- data.frame(
  participant_id = c("ID01", "ID01", "ID02"),
  day = c(1, 1, 1),
  food_code = c("A 1", "F 29", "U 3"),
  grams = c(80, 100, 200)
)
suppressWarnings(intake_density(intake_calculate(recall_df))[, 1:10])
#> # A tibble: 2 × 10
#>   participant_id   day total_energy_kcal per_kcal water protein   fat
#>   <chr>          <dbl>             <dbl>    <dbl> <dbl>   <dbl> <dbl>
#> 1 ID01               1              370.     1000  233.    81.2  15.1
#> 2 ID02               1              190      1000  774.    21.1   0  
#> # ℹ 3 more variables: carbohydrate_total <dbl>, carbohydrate_available <dbl>,
#> #   fiber <dbl>
```
