# Consult Source Bibliographic and Package Attribution Metadata

Retrieves verified metadata on the 2023 Peruvian Food Composition Tables
(authors, institutions, ISBN, legal deposit, copyright, reproduction
authorization, SHA-256 checksums, record counts) and software
attribution.

## Usage

``` r
food_metadata(section = NULL)
```

## Arguments

- section:

  Optional character scalar naming a specific metadata element (e.g.,
  \`"authors"\`, \`"institutions"\`, \`"isbn"\`, \`"record_counts"\`,
  \`"package_attribution"\`). If \`NULL\` (default), returns the full
  list.

## Value

A named list (or selected element) from \[tpca_metadata\].

## Examples

``` r
food_metadata("authors")
#> [1] "María Mercedes Reyes García"        "Víctor Iván Gómez Sánchez Prieto"  
#> [3] "Cecilia Mirtha Espinoza Barrientos"
food_metadata("isbn")
#> [1] "978-612-310-178-7"
```
