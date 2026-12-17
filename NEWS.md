# PeruFoodComp 0.1.0

* Initial release of `PeruFoodComp`: Peruvian Food Composition Data and Analysis Tools.
* Audited and standardized 100% of records from the *Tablas Peruanas de Composición de Alimentos 2023* (11th digital edition, March 2025; INS/MINSA/CENAN; ISBN 978-612-310-178-7): 1,125 individual foods across 14 food groups (Groups A--U) and 567 unique prepared foods/dishes across 1,103 socioeconomic-stratum and laboratory records (Group S), covering 22 nutritional components.
* Provided eight structured data objects: `tpca2023`, `tpca_foods`, `tpca_preparations`, `tpca_groups`, `tpca_components`, `tpca_metadata`, `tpca_atwater`, and `tpca_conversion`.
* Implemented food query and exploration functions (`food_data()`, `food_search()`, `food_get()`, `food_groups()`, `food_filter()`, `food_preparations()`, `nutrient_info()`, `food_metadata()`, `food_citation()`).
* Implemented multi-basis nutrient and energy calculation functions (`food_calculate()`, `food_energy()`, `food_macros()`, `food_micros()`, `food_density()`, `food_energy_distribution()`).
* Implemented food comparison, ranking, ratio, and multivariate similarity/substitution tools (`food_compare()`, `food_rank()`, `food_top()`, `food_bottom()`, `food_ratio()`, `food_similar()`, `food_substitute()`).
* Implemented recipe formulation and ingredient contribution analysis (`recipe_calculate()`, `recipe_serving()`, `recipe_compare()`, `recipe_contribution()`).
* Implemented nutritional epidemiology and dietary intake assessment workflows (`food_match()`, `intake_calculate()`, `intake_summary()`, `intake_groups()`, `intake_sources()`, `intake_density()`, `intake_check()`, `intake_coverage()`).
* Implemented exploratory statistical analysis (`food_stats()`, `food_percentiles()`, `food_correlation()`, `food_pca()`, `food_cluster()`) and publication-ready `ggplot2` visualizations (`plot_food()`, `plot_compare()`, `plot_rank()`, `plot_density()`, `plot_heatmap()`, `plot_radar()`, `plot_correlation()`, `plot_pca()`, `plot_groups()`, `plot_energy()`, `plot_sources()`, `plot_missing()`).
* Implemented transparent data quality and export utilities (`data_validate()`, `data_missing()`, `data_coverage()`, `data_duplicates()`, `data_dictionary()`, `data_check_energy()`, `data_export()`).
* Included the interactive bilingual (`ES`/`EN`) **PeruFoodComp Explorer** Shiny dashboard (`run_dashboard()`) covering 11 specialized modules with reproducible R code generation and permanent source attribution.
