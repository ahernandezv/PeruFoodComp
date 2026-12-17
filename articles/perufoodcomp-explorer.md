# 9. Using PeruFoodComp Explorer

## Launching the Interactive Shiny Dashboard

**PeruFoodComp Explorer** provides an interactive, bilingual
(`ES`/`EN`), light/dark-mode web interface powered directly by the
analytical functions of `PeruFoodComp` (single unified calculation
engine, zero duplicate formulas).

``` r

library(PeruFoodComp)

# Launch in Spanish (default)
run_dashboard(lang = "es")

# Launch in English
run_dashboard(lang = "en")
```

## Architecture of the 11 Dashboard Modules

1.  **Overview (`1. Resumen`):** Executive indicators (`1,125` foods,
    `567` preparations / `1,103` stratified records, `15` groups, `22`
    components), interactive food-group bar chart, and nutrient
    missingness overview.
2.  **Food Explorer (`2. Explorador`):** Accent-insensitive search
    ([`food_search()`](../reference/food_search.md)), direct TPCA code
    lookup ([`food_get()`](../reference/food_get.md)), food-group and
    nutrient-range filters
    ([`food_filter()`](../reference/food_filter.md)), custom column
    selector, Excel/CSV export, and reproducible R code.
3.  **Nutrient Calculator (`3. Calculadora`):** Multi-basis nutrient
    scaling (`grams`, `100g`, `100kcal`, `1000kcal`), reported
    vs. Atwater energy table
    ([`food_energy()`](../reference/food_energy.md)), percentage energy
    distribution ([`plot_energy()`](../reference/plot_energy.md)),
    high-resolution figure downloads (`PNG`, `SVG`, `PDF`), and R code
    generation.
4.  **Food Comparison (`4. Comparación`):** Simultaneous comparison of
    2–8 foods via grouped bar charts
    ([`plot_compare()`](../reference/plot_compare.md)), standardized
    Viridis heatmaps ([`plot_heatmap()`](../reference/plot_heatmap.md)),
    polar profiles ([`plot_radar()`](../reference/plot_radar.md)), and
    multivariate similarity tables
    ([`food_similar()`](../reference/food_similar.md)).
5.  **Nutrient Ranking (`5. Ranking`):** Top and bottom rankings per
    `100g`, `100kcal`, or `1000kcal`
    ([`food_rank()`](../reference/food_rank.md),
    [`plot_rank()`](../reference/plot_rank.md)).
6.  **Recipe Builder (`6. Recetas`):** Interactive multi-ingredient
    recipe formulation
    ([`recipe_calculate()`](../reference/recipe_calculate.md)), explicit
    warnings when ingredients lack nutrient values (`NA`), per-serving
    and per-100 g summaries, and `%` ingredient contributions
    ([`recipe_contribution()`](../reference/recipe_contribution.md)).
7.  **Dietary Assessment (`7. Ingesta Dietaria`):** Strictly local
    upload of `.csv` or `.xlsx` dietary recall/survey datasets (zero
    telemetry or external transmission), built-in 24-hour recall
    demonstration dataset, column mapping, interactive manual
    disambiguation ([`food_match()`](../reference/food_match.md)),
    quality control ([`intake_check()`](../reference/intake_check.md)),
    person-day and participant summaries
    ([`intake_summary()`](../reference/intake_summary.md)), food-group
    consumption ([`intake_groups()`](../reference/intake_groups.md)),
    and top dietary food sources
    ([`intake_sources()`](../reference/intake_sources.md),
    [`plot_sources()`](../reference/plot_sources.md)).
8.  **Food Analytics (`8. Analítica`):** Group descriptive statistics
    ([`food_stats()`](../reference/food_stats.md)), distributions
    ([`plot_density()`](../reference/plot_density.md)), correlation
    heatmaps ([`plot_correlation()`](../reference/plot_correlation.md)),
    PCA biplots ([`plot_pca()`](../reference/plot_pca.md)), and
    multivariate clustering
    ([`food_cluster()`](../reference/food_cluster.md)).
9.  **Data Quality (`9. Calidad`):** Group-by-nutrient coverage
    heatmaps, internal mass-balance and energy checks
    ([`data_validate()`](../reference/data_validate.md),
    [`data_check_energy()`](../reference/data_check_energy.md)), and
    cell-by-cell PDF-vs-Excel audit summaries.
10. **Data Download (`10. Descargas`):** One-click export of `tpca2023`
    (`.xlsx`, `.csv`, `.rds`), bilingual variable dictionary, `.bib`/APA
    citations, and SHA-256 metadata.
11. **About and Credits (`11. Créditos`):** Complete INS/MINSA/CENAN
    authorship credits, software license separation, and institutional
    independence notice.
