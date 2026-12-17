# 10. Data Sources, Attribution and Methodology

## Primary Data Authorship and Institutional Recognition

All nutritional composition data, official food codes, Spanish food
names, food-specific Atwater factors, and nitrogen conversion factors
distributed in `PeruFoodComp` originate from the official publication:

- **Title:** *Tablas peruanas de composición de alimentos* (*Tablas
  Peruanas de Composición de Alimentos 2023*)
- **Authors:** María Mercedes Reyes García; Víctor Iván Gómez Sánchez
  Prieto; Cecilia Mirtha Espinoza Barrientos
- **Institutions:** Ministerio de Salud del Perú (MINSA); Instituto
  Nacional de Salud (INS); Centro Nacional de Alimentación, Nutrición y
  Vida Saludable (CENAN) — Subdirección de Laboratorios de Control de
  Calidad de Alimentos y Nutrición
- **Edition & Publication:** 11th digital edition (2023 digital version;
  reproduced March 2025), 187 pages
- **ISBN:** `978-612-310-178-7`
- **Legal Deposit (Biblioteca Nacional del Perú):** `N.° 2025-02396`
- **Copyright:** © Instituto Nacional de Salud, 2025
  (`https://www.ins.gob.pe`) / © Ministerio de Salud, 2025
  (`https://www.minsa.gob.pe`)
- **Official Reproduction Authorization (PDF p. 2):** \> *“La versión
  electrónica de este documento se encuentra disponible en forma
  gratuita en www.ins.gob.pe. Se autoriza su reproducción total o
  parcial, siempre y cuando se cite la fuente.”*

Group S (*Alimentos preparados*) additionally incorporates out-of-home
menu evaluations conducted across 1,738 establishments in Lima
Metropolitana and Callao under the CENAN–INEI *Encuesta para medir la
composición nutricional de los principales alimentos consumidos fuera
del hogar* (ENCONUT), stratified across socioeconomic strata `A`
(highest) through `E` (lowest), alongside 53 laboratory-analyzed
preparations marked with `*`.

## Differentiation of Intellectual Contributions

1.  **Authorship of Original Data:** María Mercedes Reyes García, Víctor
    Iván Gómez Sánchez Prieto, Cecilia Mirtha Espinoza Barrientos,
    CENAN, INS, and MINSA (with INEI for ENCONUT survey preparations).
2.  **Package Software Architecture & Maintenance:** Akram
    Hernández-Vásquez.
3.  **Source Auditing, Processing & FAO/INFOODS Standardization:** Akram
    Hernández-Vásquez.
4.  **Statistical, Recipe & Nutritional Epidemiology Algorithms:** Akram
    Hernández-Vásquez.
5.  **Interactive Dashboard (`PeruFoodComp Explorer`):** Akram
    Hernández-Vásquez.

## Licensing Boundary and Institutional Independence

- The **software code** of `PeruFoodComp` is released under the **MIT
  License** (Copyright © 2026 Akram Hernández-Vásquez).
- The MIT software license is **not** assigned to the primary INS/MINSA
  food composition dataset, which remains under the copyright of INS and
  MINSA and is redistributed under their express attribution-based
  reproduction authorization.
- `PeruFoodComp` is an independent scientific software project and does
  **not** imply institutional endorsement, sponsorship, or certification
  by INS or MINSA.

``` r

library(PeruFoodComp)
citation("PeruFoodComp")
#> To cite PeruFoodComp in publications, please cite BOTH the original
#> 2023 Peruvian Food Composition Tables (primary data source) and the
#> PeruFoodComp R package (software implementation):
#> 
#>   Reyes García, M. M., Gómez Sánchez Prieto, V. I., & Espinoza
#>   Barrientos, C. M. (2023). Tablas peruanas de composición de alimentos
#>   (11.ª ed. digital, marzo 2025). Lima: Ministerio de Salud, Instituto
#>   Nacional de Salud, Centro Nacional de Alimentación, Nutrición y Vida
#>   Saludable. ISBN 978-612-310-178-7. Disponible en
#>   https://www.ins.gob.pe
#> 
#>   Hernández-Vásquez, A. (2026). PeruFoodComp: Peruvian Food Composition
#>   Data and Analysis Tools. R package version 0.1.0.
#> 
#> Note: PeruFoodComp is an independent scientific software implementation
#> and does not imply institutional endorsement by INS or MINSA.
#> 
#> To see these entries in BibTeX format, use 'print(<citation>,
#> bibtex=TRUE)', 'toBibtex(.)', or set
#> 'options(citation.bibtex.max=999)'.
```
