# Retrieve Official Bibliographic Citation for the Primary Data and Software

Returns the official bibliographic reference for the \*Tablas Peruanas
de Composicion de Alimentos 2023\* (INS/MINSA/CENAN), clearly
differentiating the intellectual authorship of the primary data from the
\`PeruFoodComp\` R software implementation.

## Usage

``` r
food_citation(
  format = c("both", "apa", "vancouver", "bibtex", "citation"),
  print = TRUE
)
```

## Arguments

- format:

  Output format: \`"both"\` (default, formatted APA + software
  recommendation), \`"apa"\`, \`"vancouver"\`, \`"bibtex"\`, or
  \`"citation"\` (delegates to \`utils::citation("PeruFoodComp")\`).

- print:

  Logical; if \`TRUE\` (default), prints the formatted citation to the
  console and returns it invisibly.

## Value

Character string (or \`"citation"\` object when \`format =
"citation"\`).

## Examples

``` r
food_citation("apa")
#> Reyes García, M. M., Gómez Sánchez Prieto, V. I., & Espinoza Barrientos, C. M. (2023). Tablas peruanas de composición de alimentos (11.ª ed. digital, marzo 2025). Ministerio de Salud, Instituto Nacional de Salud, Centro Nacional de Alimentación, Nutrición y Vida Saludable. ISBN 978-612-310-178-7. 
food_citation("bibtex", print = FALSE)
#> [1] "@book{ReyesGarcia2023TPCA,\n  author    = {Reyes Garc{\\'i}a, Mar{\\'i}a Mercedes and G{\\'o}mez S{\\'a}nchez Prieto, V{\\'i}ctor Iv{\\'a}n and Espinoza Barrientos, Cecilia Mirtha},\n  title     = {Tablas peruanas de composici{\\'o}n de alimentos},\n  edition   = {11a edici{\\'o}n digital (marzo 2025)},\n  year      = {2023},\n  publisher = {Ministerio de Salud, Instituto Nacional de Salud, Centro Nacional de Alimentaci{\\'o}n, Nutrici{\\'o}n y Vida Saludable},\n  address   = {Lima, Per{\\'u}},\n  isbn      = {978-612-310-178-7},\n  url       = {https://www.ins.gob.pe}\n}\n\n@manual{HernandezVasquez2026PeruFoodComp,\n  author    = {Hern{\\'a}ndez-V{\\'a}squez, Akram},\n  title     = {PeruFoodComp: Peruvian Food Composition Data and Analysis Tools},\n  year      = {2026},\n  note      = {R package version 0.1.0}\n}"
```
