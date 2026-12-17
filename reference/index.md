# Package index

## Validated TPCA 2023 Datasets

Primary food composition table, catalogs, FAO/INFOODS dictionary,
conversion factors, and verified source metadata from the 2023 Peruvian
Food Composition Tables (INS/MINSA/CENAN).

- [`tpca2023`](tpca2023.md) : Peruvian Food Composition Tables 2023
  (Complete Validated Database)
- [`tpca_foods`](tpca_foods.md) : Catalog of Individual Peruvian Foods
  (Groups A to U)
- [`tpca_preparations`](tpca_preparations.md) : Catalog of Prepared
  Foods and Dishes (Group S)
- [`tpca_groups`](tpca_groups.md) : Food and Preparation Groups in TPCA
  2023
- [`tpca_components`](tpca_components.md) : Dictionary of Nutritional
  Components and FAO/INFOODS Identifiers
- [`tpca_metadata`](tpca_metadata.md) : Source Bibliographic,
  Institutional, and Attribution Metadata
- [`tpca_atwater`](tpca_atwater.md) : Specific Atwater Energy Conversion
  Factors (TPCA 2023 Table 4)
- [`tpca_conversion`](tpca_conversion.md) : Nitrogen-to-Protein and
  Nutritional Conversion Factors (TPCA 2023 Table 5 & Page 7)

## Food Query and Exploration

- [`food_data()`](food_data.md) : Retrieve the Validated 2023 Peruvian
  Food Composition Database
- [`food_search()`](food_search.md) : Search Peruvian Foods and
  Preparations by Name
- [`food_get()`](food_get.md) : Consult Peruvian Foods or Preparations
  by Official TPCA Code
- [`food_groups()`](food_groups.md) : Consult TPCA 2023 Food Groups
- [`food_filter()`](food_filter.md) : Filter Peruvian Foods by
  Nutritional Characteristics
- [`food_preparations()`](food_preparations.md) : Consult Prepared Foods
  and Dishes (Group S)
- [`nutrient_info()`](nutrient_info.md) : Obtain Nutritional Component
  Metadata and FAO/INFOODS Definitions
- [`food_metadata()`](food_metadata.md) : Consult Source Bibliographic
  and Package Attribution Metadata
- [`food_citation()`](food_citation.md) : Retrieve Official
  Bibliographic Citation for the Primary Data and Software

## Nutritional & Energy Calculation

- [`food_calculate()`](food_calculate.md) : Calculate Nutritional
  Composition Across Edible Quantities and Energy Bases
- [`food_energy()`](food_energy.md) : Calculate and Contrast Reported
  vs. Factor-Estimated Food Energy
- [`food_macros()`](food_macros.md) : Extract Macronutrient and
  Proximate Composition
- [`food_micros()`](food_micros.md) : Extract Micronutrient Composition
  (Minerals and Vitamins)
- [`food_density()`](food_density.md) : Calculate Isoenergetic Nutrient
  Density
- [`food_energy_distribution()`](food_energy_distribution.md) :
  Percentage Macronutrient Energy Distribution

## Food Comparison, Ranking & Similarity

- [`food_compare()`](food_compare.md) : Compare Nutritional Profiles
  Across Peruvian Foods
- [`food_rank()`](food_rank.md) : Order Peruvian Foods by Nutrient
  Content or Nutrient Density
- [`food_top()`](food_top.md) : Identify Peruvian Foods with the Highest
  Content of a Nutrient
- [`food_bottom()`](food_bottom.md) : Identify Peruvian Foods with the
  Lowest Content of a Nutrient
- [`food_ratio()`](food_ratio.md) : Compute Ratios Between Pairs of
  Nutritional Components
- [`food_similar()`](food_similar.md) : Identify Nutritionally Similar
  Peruvian Foods in Multivariate Space
- [`food_substitute()`](food_substitute.md) : Propose Candidate
  Nutritional Alternatives by Multivariate Profile Similarity

## Recipe Formulation & Contribution Analysis

- [`recipe_calculate()`](recipe_calculate.md) : Calculate Nutritional
  Composition of a Multi-Ingredient Recipe
- [`recipe_serving()`](recipe_serving.md) : Extract or Recalculate
  Per-Serving Recipe Composition
- [`recipe_compare()`](recipe_compare.md) : Compare Nutritional Profiles
  Across Multiple Recipes
- [`recipe_contribution()`](recipe_contribution.md) : Quantify
  Ingredient Contributions Within a Recipe

## Nutritional Epidemiology & Dietary Intake

- [`food_match()`](food_match.md) : Link Dietary Recall and Survey Food
  Descriptions to TPCA 2023 Codes
- [`intake_calculate()`](intake_calculate.md) : Estimate Item-Level
  Nutritional Intake from Dietary Assessment Data
- [`intake_summary()`](intake_summary.md) : Summarize Observed Dietary
  Intake by Participant-Day, Participant, or Meal
- [`intake_groups()`](intake_groups.md) : Quantify Dietary Consumption
  by TPCA Food Groups
- [`intake_sources()`](intake_sources.md) : Identify Top Dietary Food
  Sources of a Target Nutrient
- [`intake_density()`](intake_density.md) : Estimate Dietary Nutrient
  Density per 1,000 kcal
- [`intake_check()`](intake_check.md) : Audit Dietary Assessment
  Datasets for Incomplete or Implausible Records
- [`intake_coverage()`](intake_coverage.md) : Evaluate Food Linkage and
  Nutrient Analytical Coverage in Dietary Data

## Exploratory Multivariate Statistics

- [`food_stats()`](food_stats.md) : Descriptive Statistics of
  Nutritional Composition by Food Group
- [`food_percentiles()`](food_percentiles.md) : Empirical Percentiles of
  Nutritional Composition
- [`food_correlation()`](food_correlation.md) : Correlation Analysis
  Across Nutritional Components
- [`food_pca()`](food_pca.md) : Principal Component Analysis (PCA) of
  Peruvian Food Composition Profiles
- [`food_cluster()`](food_cluster.md) : Multivariate Clustering of
  Peruvian Foods by Nutritional Profile

## Scientific Visualization (ggplot2)

- [`theme_tpca()`](theme_tpca.md) : Publication-Ready ggplot2 Theme for
  PeruFoodComp
- [`plot_food()`](plot_food.md) : Plot Nutritional Profile of a Single
  Peruvian Food
- [`plot_compare()`](plot_compare.md) : Plot Side-by-Side Nutritional
  Comparison of Multiple Foods
- [`plot_rank()`](plot_rank.md) : Plot Top- or Bottom-Ranked Peruvian
  Foods for a Target Nutrient
- [`plot_density()`](plot_density.md) : Plot Nutrient Distribution
  Across Peruvian Food Groups
- [`plot_heatmap()`](plot_heatmap.md) : Plot Standardized Nutritional
  Heatmap Across Selected Foods
- [`plot_radar()`](plot_radar.md) : Plot Polar / Radar Multivariate
  Nutritional Profile
- [`plot_correlation()`](plot_correlation.md) : Plot
  Nutrient-by-Nutrient Correlation Matrix
- [`plot_pca()`](plot_pca.md) : Plot PCA Biplot of Peruvian Foods and
  Nutrient Loadings
- [`plot_groups()`](plot_groups.md) : Plot Food Group Record Counts or
  Group-Level Nutrient Medians
- [`plot_energy()`](plot_energy.md) : Plot Stacked Percentage
  Macronutrient Energy Distribution
- [`plot_sources()`](plot_sources.md) : Plot Top Dietary Food Sources of
  a Nutrient
- [`plot_missing()`](plot_missing.md) : Plot Missing Data and Analytical
  Completeness Across Nutrients

## Data Quality, Validation & Export

- [`data_validate()`](data_validate.md) : Validate Nutritional Internal
  Consistency of Food Composition Data
- [`data_missing()`](data_missing.md) : Summarize Missing (\`NA\`) and
  Zero/Trace (\`0\`) Values Across Nutrients
- [`data_coverage()`](data_coverage.md) : Evaluate Analytical
  Completeness Coverage of TPCA 2023
- [`data_duplicates()`](data_duplicates.md) : Detect Duplicate Codes,
  Shared Food Names, or Identical Nutrient Profiles
- [`data_dictionary()`](data_dictionary.md) : Retrieve the Bilingual
  Data Dictionary of PeruFoodComp
- [`data_check_energy()`](data_check_energy.md) : Audit Energy Unit
  Conversion and Atwater Consistency Across Records
- [`data_export()`](data_export.md) : Export Food Composition or
  Analysis Tables with Mandatory Source Attribution

## Interactive Shiny Dashboard

- [`run_dashboard()`](run_dashboard.md) : Launch the Interactive
  PeruFoodComp Explorer Shiny Dashboard
