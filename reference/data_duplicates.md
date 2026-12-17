# Detect Duplicate Codes, Shared Food Names, or Identical Nutrient Profiles

Screens \[tpca2023\] for: - \`duplicate_record_ids\`: Any duplicated
primary key \`record_id\` (expected \`0\`). -
\`shared_names_distinct_codes\`: Distinct \`food_code\` entries sharing
the exact same Spanish \`food_name_clean\` (e.g., \`"Cebiche de
pescado"\` in \`SE 25\` Entradas vs. \`SS 59\` Segundos; \`"Chicha de
jora"\` in \`H 4\` vs. \`SR 18\`). - \`identical_nutrient_profiles\`:
Distinct \`food_code\` entries sharing identical values across all 22
nutritional components (e.g., 100 refined vegetable oils \`D 3\`–\`D
5\`).

## Usage

``` r
data_duplicates(data = NULL)
```

## Arguments

- data:

  Optional food composition tibble (defaults to \[tpca2023\]).

## Value

A named list of three tibbles (\`\$duplicate_record_ids\`,
\`\$shared_names_distinct_codes\`, \`\$identical_nutrient_profiles\`).

## Examples

``` r
dups <- data_duplicates()
dups$shared_names_distinct_codes
#> # A tibble: 6 × 3
#>   food_group_code food_code food_name_clean   
#>   <chr>           <chr>     <chr>             
#> 1 L               L 17      Caldo de res      
#> 2 S               SE 13     Caldo de res      
#> 3 S               SE 25     Cebiche de pescado
#> 4 S               SS 59     Cebiche de pescado
#> 5 H               H 4       Chicha de jora    
#> 6 S               SR 18     Chicha de jora    
```
