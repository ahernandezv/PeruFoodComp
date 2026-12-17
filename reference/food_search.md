# Search Peruvian Foods and Preparations by Name

Searches the 2023 Peruvian Food Composition Tables using
case-insensitive, accent/tilde-insensitive token matching, with optional
approximate (fuzzy) matching for typographical variations. Candidate
matches are always returned transparently without silently selecting
ambiguous items.

## Usage

``` r
food_search(
  query,
  type = c("all", "food", "preparation"),
  groups = NULL,
  fuzzy = FALSE,
  max_distance = 0.2,
  limit = 100
)
```

## Arguments

- query:

  Non-empty character string to search for (e.g., \`"quinua"\`,
  \`"kiwicha"\`, \`"aji charapita"\`, \`"sangrecita"\`).

- type:

  Record filter: \`"all"\` (default), \`"food"\`, or \`"preparation"\`.

- groups:

  Optional character vector of food group codes (\`"A"\`–\`"U"\`,
  \`"S"\`).

- fuzzy:

  Logical; if \`TRUE\`, appends approximate matches (via normalized
  Levenshtein similarity) when exact/substring matches are few or when
  spelling variants exist. Default is \`FALSE\`.

- max_distance:

  Numeric in \`(0, 0.5\]\`; maximum relative generalized edit distance
  for \`fuzzy = TRUE\`. Default is \`0.2\`.

- limit:

  Positive integer; maximum number of records returned (\`NULL\` for all
  matches). Default is \`100\`.

## Value

A tibble of matching records from \[tpca2023\] with two additional
diagnostic columns placed after \`food_name_clean\`: \`match_type\`
(\`"exact"\`, \`"prefix"\`, \`"token"\`, or \`"fuzzy"\`) and
\`match_score\` (numeric in \`\[0, 1\]\`, where \`1\` indicates an exact
normalized match).

## Details

Spanish diacritics (acute accents on vowels, \`n\` with tilde, and \`u\`
with diaeresis) and upper/lower case are normalized symmetrically on
both query and target names while preserving the official Spanish food
names in the returned tibble.

## References

Reyes Garcia et al. (2023). \*Tablas peruanas de composicion de
alimentos\*. INS/MINSA/CENAN.

## Examples

``` r
food_search("kiwicha")[, c("food_code", "food_name_clean", "match_type", "energy_kcal")]
#> # A tibble: 11 × 4
#>    food_code food_name_clean                              match_type energy_kcal
#>    <chr>     <chr>                                        <chr>            <dbl>
#>  1 A 97      Kiwicha, harina de                           prefix             352
#>  2 A 178     Kiwicha tostada, harina de                   prefix             364
#>  3 A 99      Kiwicha, precocida, hojuela de               prefix             400
#>  4 A 1       Kiwicha, achita o achis o amaranto           prefix             351
#>  5 A 177     Kiwicha pop de Lima (listo para consumo)     prefix             410
#>  6 A 100     Kiwicha, precocida, hojuela de (orgánica)    prefix             352
#>  7 A 98      Kiwicha pop de Huánuco (listo para consumo)  prefix             370
#>  8 A 136     Pan 3 granos (quinua, cañihua y kiwicha) de… token              219
#>  9 A 164     Avena con kiwicha, canela y clavo en polvo,… token              342
#> 10 A 157     Siete harinas (trigo, habas, arvejas, kiwic… token              347
#> 11 A 166     Avena con cereales andinos (cañihua, kiwich… token              349
food_search("aji charapita")[, c("food_code", "food_name_clean", "vitamin_c")]
#> # A tibble: 1 × 3
#>   food_code food_name_clean                       vitamin_c
#>   <chr>     <chr>                                     <dbl>
#> 1 B 90      Ají charapita, con pepas y sin tronco      4.26
food_search("quinua", groups = "A", limit = 5)[, c("food_code", "food_name_clean")]
#> # A tibble: 5 × 2
#>   food_code food_name_clean   
#>   <chr>     <chr>             
#> 1 A 54      Quinua            
#> 2 A 53      Quinua cocida     
#> 3 A 58      Quinua, harina de 
#> 4 A 61      Quinua, sémola de 
#> 5 A 50      Quinua, afrecho de
```
