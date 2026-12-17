# 6. Nutritional Epidemiology Applications

## Epidemiological Distinctions: Observed vs. Usual Intake and Survey Design

When applying `PeruFoodComp` in population nutrition research, three
methodological safeguards are built into the package:

1.  **Observed vs. Usual Intake:** Daily sums
    (`intake_summary(by = "person_day")`) and multi-day arithmetic means
    (`by = "person"`) estimate **observed dietary intake**. Estimating
    **usual intake distributions** or nutrient inadequacy prevalence
    (`EAR` cut-point method) requires statistical shrinkage models
    removing within-person day-to-day variance (e.g., NCI or ISU
    methods) across replicate recalls.
2.  **Complex Survey Design:** Sample summaries (`by = "sample"`) are
    unweighted and do not confer population representativeness unless
    survey weights, strata, and primary sampling units (`PSU`) are
    modeled (e.g., with the `survey` package).
3.  **Missing Analytical Values in Food Composition Tables:** Unreported
    components in TPCA 2023 (`NA`, printed as `•`) are tracked per
    participant-day (`n_any_nutrient_missing`) and per nutrient
    ([`intake_coverage()`](../reference/intake_coverage.md)) so
    incomplete sums are never misreported as complete intakes.

## Food-Group Contributions and Major Dietary Sources of Micronutrients

``` r

library(PeruFoodComp)

cohort_recall <- data.frame(
  participant_id = rep(paste0("ID", sprintf("%02d", 1:6)), each = 4),
  day = rep(1L, 24),
  food_code = c(
    "A 3", "F 29", "U 3", "C 5",
    "A 56", "T 2", "B 1", "G 14",
    "A 1", "E 32", "U 54", "C 78",
    "A 3", "F 83", "T 61", "B 90",
    "A 56", "F 29", "U 3", "G 14",
    "A 1", "T 2", "E 32", "C 5"
  ),
  grams = c(
    140, 75, 160, 80,
    90, 130, 70, 50,
    65, 95, 80, 150,
    160, 110, 140, 20,
    85, 60, 170, 45,
    70, 120, 90, 75
  )
)

intk_epi <- intake_calculate(cohort_recall)

# 1. Caloric and gram share by TPCA food group
intake_groups(intk_epi, by = "sample")
#> # A tibble: 8 × 7
#>   food_group_code food_group    n_records grams pct_grams energy_kcal pct_energy
#>   <chr>           <chr>             <int> <dbl>     <dbl>       <dbl>      <dbl>
#> 1 A               Cereales y d…         6   610     26.2       2159.       49.2 
#> 2 U               Tubérculos, …         3   410     17.6        571.       13.0 
#> 3 T               Leguminosas …         3   390     16.7        380.        8.68
#> 4 F               Carnes y der…         3   245     10.5        341.        7.78
#> 5 E               Pescados y m…         2   185      7.94       340.        7.76
#> 6 C               Frutas y der…         3   305     13.1        331.        7.54
#> 7 G               Leches y der…         2    95      4.08       252.        5.74
#> 8 B               Verduras, ho…         2    90      3.86        11.6       0.26

# 2. Top dietary food sources of iron in the study sample
fe_sources <- intake_sources(intk_epi, nutrient = "iron", top_n = 8, level = "food")
fe_sources[, c("rank", "record_id", "food_name_clean", "total_amount", "unit", "pct_contribution", "cumulative_pct")]
#> # A tibble: 8 × 7
#>    rank record_id food_name_clean            total_amount unit  pct_contribution
#>   <int> <chr>     <chr>                             <dbl> <chr>            <dbl>
#> 1     1 F29       Pollo, sangre de, sancoch…        70.2  mg               49.3 
#> 2     2 U54       Papa, chuño negro, harina…        18.4  mg               12.9 
#> 3     3 E32       Pescado bonito, seco sala…        11.3  mg                7.92
#> 4     4 B1        Acelga, hojas de, sin tal…        10.1  mg                7.07
#> 5     5 A1        Kiwicha, achita o achis o…         9.88 mg                6.94
#> 6     6 A56       Quinua dulce, blanca (Pun…         9.28 mg                6.51
#> 7     7 T2        Arveja, fresca sin vaina           4.25 mg                2.98
#> 8     8 A3        Arroz blanco corriente             3.12 mg                2.19
#> # ℹ 1 more variable: cumulative_pct <dbl>

plot_sources(fe_sources)
```

![](nutritional-epidemiology_files/figure-html/unnamed-chunk-2-1.png)

## Quantitative FFQ Daily Frequency Support

For semi-quantitative or quantitative food frequency questionnaires
(`FFQ`), pass daily equivalence frequencies (`1` = once/day, `3/7` = 3
times/week, `1/30` = once/month) via `freq_col`:

``` r

ffq_df <- data.frame(
  participant_id = c("FFQ01", "FFQ01", "FFQ01"),
  day = c(1, 1, 1),
  food_code = c("A 56", "F 29", "G 14"),
  portion_grams = c(90, 80, 45),
  daily_freq = c(3 / 7, 2 / 7, 1.0)
)
ffq_intk <- intake_calculate(ffq_df, grams_col = "portion_grams", freq_col = "daily_freq")
suppressWarnings(intake_summary(ffq_intk, by = "person", nutrients = c("energy_kcal", "protein", "iron", "calcium")))
#> # A tibble: 1 × 10
#>   participant_id n_recall_days total_items total_unlinked_items
#>   <chr>                  <int>       <int>                <int>
#> 1 FFQ01                      1           3                    0
#> # ℹ 6 more variables: total_items_with_missing_nutrients <int>,
#> #   mean_daily_grams <dbl>, energy_kcal <dbl>, protein <dbl>, iron <dbl>,
#> #   calcium <dbl>
```

*Data Source: Tablas Peruanas de Composición de Alimentos 2023
(INS/MINSA/CENAN).*
