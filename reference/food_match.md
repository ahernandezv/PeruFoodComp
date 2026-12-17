# Link Dietary Recall and Survey Food Descriptions to TPCA 2023 Codes

High-efficiency linkage engine for 24-hour dietary recalls (\`R24h\`),
weighed food records, household consumption surveys, and quantitative
food frequency questionnaires (\`FFQ\`). Deduplicates unique keys prior
to matching so large epidemiological datasets (100,000+ rows) are
processed rapidly.

Ambiguous or approximate matches are \*\*never\*\* silently assigned:
every row receives a transparent \`match_status\` (\`"manual_map"\`,
\`"exact_code"\`, \`"exact_name"\`, \`"ambiguous_stratum"\`,
\`"ambiguous_name"\`, \`"fuzzy_candidate"\`, or \`"unmatched"\`) and
candidate suggestions for manual review.

## Usage

``` r
food_match(
  data,
  food_col = NULL,
  code_col = NULL,
  stratum_col = NULL,
  type = c("all", "food", "preparation"),
  max_distance = 0.18,
  manual_map = NULL
)
```

## Arguments

- data:

  A data frame of dietary consumption records.

- food_col:

  Optional column name containing free-text Spanish food names (default
  \`"food_name"\` if present in \`data\`).

- code_col:

  Optional column name containing TPCA food codes or \`record_id\` keys
  (default \`"food_code"\` if present in \`data\`).

- stratum_col:

  Optional column name containing Group S socioeconomic strata
  (\`"A"\`–\`"E"\`).

- type:

  Scope of candidate TPCA records: \`"all"\` (default), \`"food"\`, or
  \`"preparation"\`.

- max_distance:

  Maximum relative edit distance for suggesting \`"fuzzy_candidate"\`
  items (default \`0.18\`).

- manual_map:

  Optional named character vector or 2-column data frame (\`raw_value\`,
  \`record_id\`) providing researcher-verified overrides for ambiguous
  or local food names.

## Value

The input \`data\` as a tibble augmented with linkage columns:
\`matched_record_id\`, \`matched_food_code\`, \`matched_food_name\`,
\`match_status\`, \`match_confidence\`, and \`candidate_options\`.

## References

Reyes Garcia et al. (2023). \*Tablas peruanas de composicion de
alimentos\*. INS/MINSA/CENAN.

## Examples

``` r
recall_raw <- data.frame(
  participant_id = c("P01", "P01", "P02", "P02"),
  day = c(1, 1, 1, 1),
  food_name = c("Kiwicha, achita o achis o amaranto", "Cebiche de pescado",
                "Quinua blanca", "Alimento desconocido"),
  grams = c(60, 250, 80, 50)
)
food_match(recall_raw, food_col = "food_name")[, c("food_name", "matched_record_id",
                                                   "match_status", "candidate_options")]
#> # A tibble: 4 × 4
#>   food_name                     matched_record_id match_status candidate_options
#>   <chr>                         <chr>             <chr>        <chr>            
#> 1 Kiwicha, achita o achis o am… A1                exact_name   NA               
#> 2 Cebiche de pescado            NA                ambiguous_n… SE25_A (S); SE25…
#> 3 Quinua blanca                 NA                ambiguous_n… A51: Quinua blan…
#> 4 Alimento desconocido          NA                unmatched    NA               
```
