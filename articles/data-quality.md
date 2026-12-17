# 8. Data Quality and Reproducibility

## Transparent Data Auditing Without Silent Modification

A core scientific principle of `PeruFoodComp` is **verbatim fidelity to
the primary official source**:

- All 2,228 records and 22 nutritional components (`49,016` cells) were
  cross-validated cell-by-cell against an independent bounding-box
  coordinate extraction of the official 187-page PDF (*Tablas Peruanas
  de Composición de Alimentos 2023*, ISBN `978-612-310-178-7`),
  confirming **0 semantic mismatches** once Excel IEEE-754 binary
  serialization artifacts (`1,167` cells) were rounded to the exact
  decimal precision of Table 6 (PDF p. 10).
- Missing values (`•` in PDF -\> `NA`) are strictly distinguished from
  zero/trace values (`0`, `0.0`, `0.00` -\> `0`).
- Internal mathematical anomalies present in the primary INS/CENAN
  publication itself are preserved unchanged and surfaced reproducibly
  through [`data_validate()`](../reference/data_validate.md) and
  [`data_check_energy()`](../reference/data_check_energy.md).

``` r

library(PeruFoodComp)

# SHA-256 cryptographic hashes of the original files
food_metadata("source_checksums_sha256")
#> $excel_file
#> [1] "Tablas_Peruanas_Composicion_Alimentos_A_S.xlsx"
#> 
#> $excel_sha256
#> [1] "08e89fa0fb01a22eed4e1c6cdcb96de9533b570ce4f25df2bde494398cd9ed73"
#> 
#> $pdf_file
#> [1] "tpca-2025-2.pdf"
#> 
#> $pdf_sha256
#> [1] "f6b32f1834b9640b533cb06cdca40b4946f331ebbd69b3bd11a59af5e4848485"
```

## Completeness and Missingness Across Nutrients and Food Groups

``` r

head(data_missing(type = "all"), 12)
#> # A tibble: 12 × 8
#>    nutrient            n_total n_reported n_missing pct_missing pct_completeness
#>    <chr>                 <int>      <int>     <int>       <dbl>            <dbl>
#>  1 energy_kcal            2228       2228         0        0               100  
#>  2 energy_kj              2228       2228         0        0               100  
#>  3 water                  2228       2226         2        0.09             99.9
#>  4 protein                2228       2221         7        0.31             99.7
#>  5 fat                    2228       2221         7        0.31             99.7
#>  6 carbohydrate_total     2228       2189        39        1.75             98.2
#>  7 carbohydrate_avail…    2228       1655       573       25.7              74.3
#>  8 fiber                  2228       1660       568       25.5              74.5
#>  9 ash                    2228       2219         9        0.4              99.6
#> 10 calcium                2228       2005       223       10.0              90.0
#> 11 phosphorus             2228       1979       249       11.2              88.8
#> 12 zinc                   2228       1723       505       22.7              77.3
#> # ℹ 2 more variables: n_zero_or_trace <int>, pct_zero_or_trace <dbl>
data_coverage(by = "record_type")
#> # A tibble: 2 × 7
#>   record_type n_records n_unique_codes total_cells reported_cells
#>   <chr>           <int>          <int>       <int>          <dbl>
#> 1 preparation      1103            567       24266          22424
#> 2 food             1125           1125       24750          18197
#> # ℹ 2 more variables: mean_nutrients_per_record <dbl>, pct_coverage <dbl>
plot_missing(by_group = TRUE, type = "all")
```

![](data-quality_files/figure-html/unnamed-chunk-3-1.png)

## Internal Consistency and Energy Conversion Auditing

``` r

val <- data_validate()
val$summary
#> # A tibble: 6 × 3
#>   rule                           n_flagged n_evaluated_records
#>   <chr>                              <int>               <int>
#> 1 negative_value                         0                2228
#> 2 proximate_gt_100g                      0                2228
#> 3 proximate_sum_deviation              807                2228
#> 4 available_cho_exceeds_total            2                2228
#> 5 carbohydrate_balance_deviation       280                2228
#> 6 energy_kcal_kj_deviation              55                2228

# Sample of energy kcal vs kJ discrepancies present verbatim in the official 2023 publication
en_flags <- data_check_energy()
head(en_flags[en_flags$flag_kj, c("food_code", "food_name_clean", "pdf_page", "energy_kcal", "energy_kj", "expected_kj", "kj_diff")], 8)
#> # A tibble: 8 × 7
#>   food_code food_name_clean   pdf_page energy_kcal energy_kj expected_kj kj_diff
#>   <chr>     <chr>                <int>       <dbl>     <dbl>       <dbl>   <dbl>
#> 1 A 93      Hiwicto marfil o…       22         368      1481        1540     -59
#> 2 A 94      Hiwicto negro           22         365      1469        1527     -58
#> 3 A 95      Kara ceniza o ka…       22         367      1481        1536     -55
#> 4 A 96      Kara color pajizo       22         366      1469        1531     -62
#> 5 A 162     Avena cañihua, h…       27         347      1449        1452      -3
#> 6 A 163     Avena con chía, …       27         381      1591        1594      -3
#> 7 A 164     Avena con kiwich…       27         342      1428        1431      -3
#> 8 A 167     Avena con quinua…       27         369      1541        1544      -3

# Shared official Spanish names across distinct TPCA codes
data_duplicates()$shared_names_distinct_codes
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

## Reproducible Export with Embedded Source Attribution

[`data_export()`](../reference/data_export.md) writes `.xlsx`, `.csv`,
and `.rds` files while embedding complete bibliographic attribution to
INS/MINSA/CENAN and the bilingual variable dictionary:

``` r

tmp_file <- tempfile(fileext = ".xlsx")
data_export(head(tpca2023, 15), path = tmp_file)
file.exists(tmp_file)
#> [1] TRUE
unlink(tmp_file)
```
