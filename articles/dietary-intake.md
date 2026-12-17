# 5. Dietary Intake Assessment

## Processing 24-Hour Dietary Recalls and Food Records

The dietary assessment workflow in `PeruFoodComp` is designed for
24-hour recalls (`R24h`), weighed food diaries, and quantitative FFQs:

1.  **Quality-control screening** via
    [`intake_check()`](../reference/intake_check.md).
2.  **Transparent TPCA linkage** via
    [`food_match()`](../reference/food_match.md) (never auto-selecting
    ambiguous names or strata) + researcher overrides via `manual_map`.
3.  **Coverage evaluation** via
    [`intake_coverage()`](../reference/intake_coverage.md).
4.  **Item-level nutrient calculation** via
    [`intake_calculate()`](../reference/intake_calculate.md).
5.  **Participant-day, meal, and participant summaries** via
    [`intake_summary()`](../reference/intake_summary.md) and
    [`intake_density()`](../reference/intake_density.md).

``` r

library(PeruFoodComp)

recall_24h <- data.frame(
  participant_id = c("P01", "P01", "P01", "P01", "P01", "P02", "P02", "P02"),
  day = c(1, 1, 1, 2, 2, 1, 1, 1),
  meal = c("Desayuno", "Almuerzo", "Cena", "Desayuno", "Almuerzo", "Desayuno", "Almuerzo", "Cena"),
  food_name = c(
    "Kiwicha, achita o achis o amaranto",
    "Pollo, sangre de, sancochada sin sal",
    "Camote amarillo sin cáscara",
    "Quinua dulce, blanca (Puno)",
    "Arveja fresca",
    "Queso fresco de vaca",
    "Cebiche de pescado",
    "Aguaymanto"
  ),
  grams = c(60, 90, 180, 70, 120, 50, 240, 85),
  stringsAsFactors = FALSE
)
```

### Step 1: Automated Linkage and Disambiguation

Notice that `"Cebiche de pescado"` exists in both Entradas (`SE 25`) and
Segundos (`SS 59`) across socioeconomic strata.
[`food_match()`](../reference/food_match.md) flags it as
`"ambiguous_name"` instead of guessing:

``` r

m1 <- food_match(recall_24h, food_col = "food_name")
m1[, c("participant_id", "food_name", "matched_record_id", "match_status", "candidate_options")]
#> # A tibble: 8 × 5
#>   participant_id food_name      matched_record_id match_status candidate_options
#>   <chr>          <chr>          <chr>             <chr>        <chr>            
#> 1 P01            Kiwicha, achi… A1                exact_name   NA               
#> 2 P01            Pollo, sangre… F29               exact_name   NA               
#> 3 P01            Camote amaril… U3                exact_name   NA               
#> 4 P01            Quinua dulce,… A56               exact_name   NA               
#> 5 P01            Arveja fresca  NA                ambiguous_n… T2: Arveja, fres…
#> 6 P02            Queso fresco … G14               exact_name   NA               
#> 7 P02            Cebiche de pe… NA                ambiguous_n… SE25_A (S); SE25…
#> 8 P02            Aguaymanto     C100              exact_name   NA

# Researcher resolves the ambiguous dish explicitly via manual_map
m2 <- food_match(
  recall_24h,
  food_col = "food_name",
  manual_map = c("Cebiche de pescado" = "SE25_C")
)
intake_coverage(m2)$linkage_coverage
#> # A tibble: 3 × 5
#>   match_status   n_records pct_records grams pct_grams
#>   <chr>              <int>       <dbl> <dbl>     <dbl>
#> 1 exact_name             6        75     535      59.8
#> 2 ambiguous_name         1        12.5   120      13.4
#> 3 manual_map             1        12.5   240      26.8
```

### Step 2: Calculate and Summarize Observed Dietary Intake

``` r

intk <- intake_calculate(m2, id_col = "participant_id", day_col = "day",
                         grams_col = "grams", meal_col = "meal")
#> Warning: 1 of 8 consumption record(s) (12.5%) could not be linked unambiguously
#> to TPCA 2023 (statuses: ambiguous_name). Unlinked items have NA nutrient
#> intakes; review with `intake_coverage()` or `food_match()`.

# Observed intake per participant-day
pday <- suppressWarnings(intake_summary(
  intk,
  by = "person_day",
  nutrients = c("energy_kcal", "protein", "fat", "carbohydrate_total", "fiber", "iron", "calcium", "vitamin_c")
))
pday
#> # A tibble: 3 × 15
#>   participant_id   day n_items n_linked_items n_unlinked_items
#>   <chr>          <dbl>   <int>          <int>            <int>
#> 1 P01                1       3              3                0
#> 2 P01                2       2              1                1
#> 3 P02                1       3              3                0
#> # ℹ 10 more variables: n_any_nutrient_missing <int>, total_grams <dbl>,
#> #   energy_kcal <dbl>, protein <dbl>, fat <dbl>, carbohydrate_total <dbl>,
#> #   fiber <dbl>, iron <dbl>, calcium <dbl>, vitamin_c <dbl>

# Nutrient density per 1,000 kcal
suppressWarnings(intake_density(intk, per_kcal = 1000, by = "person",
                                nutrients = c("protein", "fiber", "iron", "calcium", "zinc")))
#> # A tibble: 2 × 9
#>   participant_id n_recall_days total_energy_kcal per_kcal protein fiber  iron
#>   <chr>                  <int>             <dbl>    <dbl>   <dbl> <dbl> <dbl>
#> 1 P01                        2              353      1000    52.7  21.1 78.9 
#> 2 P02                        1              394.     1000    68.5  16.7  8.63
#> # ℹ 2 more variables: calcium <dbl>, zinc <dbl>
```

*Data Source: Tablas Peruanas de Composición de Alimentos 2023
(INS/MINSA/CENAN).*
