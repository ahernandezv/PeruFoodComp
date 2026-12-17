# Retrieve the Validated 2023 Peruvian Food Composition Database

Returns the validated 2023 Peruvian Food Composition Tables
(\`tpca2023\`), optionally filtered by record type (\`"food"\` for
Groups A–U or \`"preparation"\` for Group S) and/or food group codes.

## Usage

``` r
food_data(type = c("all", "food", "preparation"), groups = NULL)
```

## Arguments

- type:

  Character scalar: \`"all"\` (default, 2,228 records), \`"food"\`
  (1,125 individual foods in Groups A–U), or \`"preparation"\` (1,103
  prepared food records across 567 unique codes in Group S).

- groups:

  Optional character vector of food group codes (e.g., \`c("A", "T",
  "U")\`) or Spanish/English group names.

## Value

A tibble of food composition values expressed per 100 g of edible
portion (Groups A–U) or 100 g of preparation (Group S). Missing values
are represented as \`NA\` and true zeros/traces as \`0\`.

## Details

All nutritional values correspond verbatim to the \*Tablas Peruanas de
Composicion de Alimentos 2023\* (11th digital edition, March 2025;
INS/MINSA/CENAN).

## References

Reyes Garcia, M. M., Gomez Sanchez Prieto, V. I., & Espinoza Barrientos,
C. M. (2023). \*Tablas peruanas de composicion de alimentos\* (11a ed.
digital). Lima: Ministerio de Salud, Instituto Nacional de Salud. ISBN
978-612-310-178-7.

## Examples

``` r
all_items <- food_data()
nrow(all_items)
#> [1] 2228

tubers <- food_data(type = "food", groups = "U")
head(tubers[, c("food_code", "food_name_clean", "energy_kcal", "carbohydrate_total")])
#> # A tibble: 6 × 4
#>   food_code food_name_clean             energy_kcal carbohydrate_total
#>   <chr>     <chr>                             <dbl>              <dbl>
#> 1 U 1       Arracacha o racacha                  94               25.2
#> 2 U 2       Ashipa                              170               42.7
#> 3 U 3       Camote amarillo sin cáscara          95               23.4
#> 4 U 4       Camote blanco                       114               28.3
#> 5 U 5       Camote morado sin cáscara           105               25.7
#> 6 U 6       Camote, harina de                   341               84.3
```
