# Changelog

## PeruFoodComp 0.1.0

- Initial release of `PeruFoodComp`: Peruvian Food Composition Data and
  Analysis Tools.
- Audited and standardized 100% of records from the *Tablas Peruanas de
  Composición de Alimentos 2023* (11th digital edition, March 2025;
  INS/MINSA/CENAN; ISBN 978-612-310-178-7): 1,125 individual foods
  across 14 food groups (Groups A–U) and 567 unique prepared
  foods/dishes across 1,103 socioeconomic-stratum and laboratory records
  (Group S), covering 22 nutritional components.
- Provided eight structured data objects: `tpca2023`, `tpca_foods`,
  `tpca_preparations`, `tpca_groups`, `tpca_components`,
  `tpca_metadata`, `tpca_atwater`, and `tpca_conversion`.
- Implemented food query and exploration functions
  ([`food_data()`](../reference/food_data.md),
  [`food_search()`](../reference/food_search.md),
  [`food_get()`](../reference/food_get.md),
  [`food_groups()`](../reference/food_groups.md),
  [`food_filter()`](../reference/food_filter.md),
  [`food_preparations()`](../reference/food_preparations.md),
  [`nutrient_info()`](../reference/nutrient_info.md),
  [`food_metadata()`](../reference/food_metadata.md),
  [`food_citation()`](../reference/food_citation.md)).
- Implemented multi-basis nutrient and energy calculation functions
  ([`food_calculate()`](../reference/food_calculate.md),
  [`food_energy()`](../reference/food_energy.md),
  [`food_macros()`](../reference/food_macros.md),
  [`food_micros()`](../reference/food_micros.md),
  [`food_density()`](../reference/food_density.md),
  [`food_energy_distribution()`](../reference/food_energy_distribution.md)).
- Implemented food comparison, ranking, ratio, and multivariate
  similarity/substitution tools
  ([`food_compare()`](../reference/food_compare.md),
  [`food_rank()`](../reference/food_rank.md),
  [`food_top()`](../reference/food_top.md),
  [`food_bottom()`](../reference/food_bottom.md),
  [`food_ratio()`](../reference/food_ratio.md),
  [`food_similar()`](../reference/food_similar.md),
  [`food_substitute()`](../reference/food_substitute.md)).
- Implemented recipe formulation and ingredient contribution analysis
  ([`recipe_calculate()`](../reference/recipe_calculate.md),
  [`recipe_serving()`](../reference/recipe_serving.md),
  [`recipe_compare()`](../reference/recipe_compare.md),
  [`recipe_contribution()`](../reference/recipe_contribution.md)).
- Implemented nutritional epidemiology and dietary intake assessment
  workflows ([`food_match()`](../reference/food_match.md),
  [`intake_calculate()`](../reference/intake_calculate.md),
  [`intake_summary()`](../reference/intake_summary.md),
  [`intake_groups()`](../reference/intake_groups.md),
  [`intake_sources()`](../reference/intake_sources.md),
  [`intake_density()`](../reference/intake_density.md),
  [`intake_check()`](../reference/intake_check.md),
  [`intake_coverage()`](../reference/intake_coverage.md)).
- Implemented exploratory statistical analysis
  ([`food_stats()`](../reference/food_stats.md),
  [`food_percentiles()`](../reference/food_percentiles.md),
  [`food_correlation()`](../reference/food_correlation.md),
  [`food_pca()`](../reference/food_pca.md),
  [`food_cluster()`](../reference/food_cluster.md)) and
  publication-ready `ggplot2` visualizations
  ([`plot_food()`](../reference/plot_food.md),
  [`plot_compare()`](../reference/plot_compare.md),
  [`plot_rank()`](../reference/plot_rank.md),
  [`plot_density()`](../reference/plot_density.md),
  [`plot_heatmap()`](../reference/plot_heatmap.md),
  [`plot_radar()`](../reference/plot_radar.md),
  [`plot_correlation()`](../reference/plot_correlation.md),
  [`plot_pca()`](../reference/plot_pca.md),
  [`plot_groups()`](../reference/plot_groups.md),
  [`plot_energy()`](../reference/plot_energy.md),
  [`plot_sources()`](../reference/plot_sources.md),
  [`plot_missing()`](../reference/plot_missing.md)).
- Implemented transparent data quality and export utilities
  ([`data_validate()`](../reference/data_validate.md),
  [`data_missing()`](../reference/data_missing.md),
  [`data_coverage()`](../reference/data_coverage.md),
  [`data_duplicates()`](../reference/data_duplicates.md),
  [`data_dictionary()`](../reference/data_dictionary.md),
  [`data_check_energy()`](../reference/data_check_energy.md),
  [`data_export()`](../reference/data_export.md)).
- Included the interactive bilingual (`ES`/`EN`) **PeruFoodComp
  Explorer** Shiny dashboard
  ([`run_dashboard()`](../reference/run_dashboard.md)) covering 11
  specialized modules with reproducible R code generation and permanent
  source attribution.
