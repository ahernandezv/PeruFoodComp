# Registro de Decisiones Metodológicas y de Ingeniería de Software — PeruFoodComp

Este documento registra de manera transparente las decisiones
científicas, nutricionales, bioestadísticas y de arquitectura
informática adoptadas durante el desarrollo de `PeruFoodComp` (v0.1.0),
garantizando trazabilidad y reproducibilidad integral desde los archivos
originales.

------------------------------------------------------------------------

## MD-01: Alcance exclusivo sobre las Tablas Peruanas de Composición de Alimentos 2023

- **Decisión:** Restringir estrictamente la base de datos y las tablas
  auxiliares (`tpca2023`, `tpca_atwater`, `tpca_conversion`) a la 11.ª
  edición digital de las *Tablas Peruanas de Composición de Alimentos*
  (versión digital 2023; reproducida en marzo de 2025; ISBN
  `978-612-310-178-7`; INS/MINSA/CENAN), sin fusionar ni imputar valores
  externos de USDA, FAO/INFOODS u otras tablas.
- **Justificación:** Preservar la validez normativa y epidemiológica
  nacional del instrumento oficial peruano. Cuando la propia publicación
  oficial contiene alimentos imputados de tablas foráneas (identificados
  con `*`, `**`, `***`, `****` al pie de página del PDF), se conserva
  únicamente el valor publicado por el INS/CENAN y se documenta su
  origen en `data_origin` y `source_note`.

## MD-02: Preservación íntegra de archivos originales y verificación criptográfica SHA-256

- **Decisión:** Mantener intacto el directorio `archivos_fuente/` y
  generar copias idénticas verificadas por SHA-256 en
  `data-raw/original/`, excluyendo ambos de la distribución compilada
  para CRAN mediante `.Rbuildignore`.
- **Justificación:** Cumplir simultáneamente con la reproducibilidad
  científica completa en el repositorio de desarrollo y con la política
  de tamaño reducido de paquetes en CRAN (`data/` comprimido con `xz`
  ocupa ~103 KB).

## MD-03: Incorporación de Sodio (`sodium`) y Potasio (`potassium`) tras validación contra el PDF oficial

- **Decisión:** Incluir los **22 componentes nutricionales**
  efectivamente publicados en las Tablas 3 y 6 (págs. 7 y 10) del PDF
  oficial, incorporando `sodium` (`<NA>`, mg) y `potassium` (`<K>`, mg)
  además de los 20 componentes preliminares.
- **Justificación:** La página 6 del documento oficial explicita que a
  partir de la edición 2023 las columnas de sodio y potasio pasaron a
  ubicarse inmediatamente después de la columna de hierro (`<FE>`). Su
  validación directa en las 170 páginas de tablas confirmó su presencia
  tanto en los Grupos A–U como en el Grupo S. Asimismo, se documentó que
  el Grupo S omite estructuralmente la columna `<CARTBQ>`
  (`carotene_equivalents`) en la tabla publicada.

## MD-04: Normalización de artefactos binarios IEEE-754 sin alterar discrepancias oficiales

- **Decisión:** Redondear exclusivamente las `1,167` celdas del archivo
  Excel afectadas por serialización binaria IEEE-754 (ej.
  `9.199999999999999` para el valor impreso `9.2`) al número exacto de
  decimales definidos en la **Tabla 6 (pág. 10)** del PDF (`0`, `1` o
  `2` decimales), tras comprobar **0 discrepancias** frente a una
  extracción independiente por coordenadas `(x, y)` de las `49,016`
  celdas del PDF. En contraste, **ningún** valor oficial con
  inconsistencia matemática interna en el propio PDF (ej. `L 31` con
  `324 kcal` y `2438 kJ`, `SE 32 [A]` y `SP 1 [A]` con carbohidratos
  disponibles \> totales, o sumas proximales fuera de `95–105 g` en
  preparaciones ENCONUT) fue modificado.
- **Justificación:** Corregir silenciosamente valores publicados
  oficialmente vulneraría la trazabilidad regulatoria y haría que los
  cálculos de un investigador difirieran de la tabla impresa del
  INS/CENAN. En su lugar, todas las anomalías de la fuente primaria
  quedaron documentadas en `audit/data_discrepancies.csv` y son
  auditables mediante [`data_validate()`](reference/data_validate.md) y
  [`data_check_energy()`](reference/data_check_energy.md).

## MD-05: Clave primaria `record_id` para manejar la estratificación socioeconómica del Grupo S

- **Decisión:** Definir `record_id` (`food_code_norm` en ítems únicos,
  p. ej. `"A1"`, `"SS335"`; y `food_code_norm_stratum` en preparaciones
  estratificadas ENCONUT, p. ej. `"SE1_A"`..`"SE1_E"`) conservando
  intacto `food_code` oficial (`"A 1"`, `"SE 1"`), y estructurar
  `tpca_preparations` como catálogo de las `567` preparaciones únicas
  mientras `tpca2023` almacena las `1,103` filas estratificadas.
- **Justificación:** Resuelve de forma exacta la relación entre las
  **567 preparaciones únicas** reportadas en la Introducción/Tabla 1
  (págs. 4–5) y los **1,103 registros por estrato socioeconómico** de
  las páginas 106–185, evitando duplicación innecesaria de columnas
  nutricionales en los catálogos auxiliares e impidiendo selecciones
  silenciosas cuando un código del Grupo S tiene hasta 5 estratos
  distintos.

## MD-06: Diferenciación estricta entre `0` (ausente/trazas) y `NA` (no reportado)

- **Decisión:** Mapear la viñeta `•` del PDF exclusivamente a
  `NA_real_`, conservando `0` / `0.0` / `0.00` como `0` numérico, y
  prohibir en todo el paquete el reemplazo automático de `NA` por `0`.
  En recetas ([`recipe_calculate()`](reference/recipe_calculate.md)) e
  ingesta dietaria ([`intake_summary()`](reference/intake_summary.md)),
  las sumas con ingredientes/alimentos que presentan `NA` en algún
  nutriente emiten una advertencia explícita (`warning`) e indicadores
  de cobertura (`$missing_summary`, `n_any_nutrient_missing`,
  [`intake_coverage()`](reference/intake_coverage.md)).
- **Justificación:** En epidemiología nutricional, tratar valores no
  analizados como cero subestima sistemáticamente la ingesta real de
  micronutrientes con menor cobertura analítica (como folato o
  carotenos).

## MD-07: No invención de factores de rendimiento culinario ni retención de nutrientes

- **Decisión:** En
  [`recipe_calculate()`](reference/recipe_calculate.md), fijar por
  defecto la retención en `1.0` y usar la suma de pesos comestibles
  cuando el usuario no suministra `final_weight_g` o `yield_factor`,
  permitiendo que el investigador ingrese factores medidos o
  bibliográficos propios y documentando explícitamente el supuesto en
  `$metadata`.
- **Justificación:** La TPCA 2023 no publica tablas oficiales de
  factores de retención térmica ni rendimiento por método de cocción;
  inventarlos introduciría supuestos no respaldados por la fuente
  primaria.

## MD-08: Prevención de colinealidad y cierre composicional en análisis multivariados

- **Decisión:** Implementar `.check_redundant_nutrients()` en
  [`food_correlation()`](reference/food_correlation.md),
  [`food_pca()`](reference/food_pca.md) y
  [`food_cluster()`](reference/food_cluster.md) para excluir por defecto
  (`exclude_redundant = TRUE`, con mensaje informativo) pares
  determinísticamente colineales (`energy_kj = 4.184 * energy_kcal`;
  `carbohydrate_total = carbohydrate_available + fiber`; y el quinto
  componente proximal `ash` cuando se ingresan simultáneamente los cinco
  proximales que suman ~100 g). Asimismo, declarar expresamente en
  [`food_similar()`](reference/food_similar.md) y
  [`food_substitute()`](reference/food_substitute.md) que la proximidad
  matemática multivariada no constituye equivalencia clínica, dietética
  ni de biodisponibilidad.
- **Justificación:** Evitar matrices singulares, inflación artificial
  del primer componente principal y sobreinterpretación clínica de
  distancias euclidianas/coseno.

## MD-09: Separación jurídica y bibliográfica entre licencia del software y derechos de los datos

- **Decisión:** Licenciar exclusivamente el código R, pruebas,
  documentación y dashboard bajo **MIT License** (autor: Akram
  Hernández-Vásquez), reconociendo en `DESCRIPTION`
  (`role = c("dtc", "cph")`), `LICENSE`, `LICENSE.md`, `inst/CITATION`,
  `inst/ATTRIBUTION`, `inst/COPYRIGHTS`, gráficos `ggplot2`,
  exportaciones ([`data_export()`](reference/data_export.md)) y pie
  permanente del dashboard los derechos de autor del **INS** y **MINSA**
  y la autoría intelectual de **Reyes García, Gómez Sánchez Prieto y
  Espinoza Barrientos**, junto con la declaración expresa de
  independencia institucional.
- **Justificación:** Cumplir rigurosamente con la autorización oficial
  de la página 2 del PDF (*“Se autoriza su reproducción total o parcial,
  siempre y cuando se cite la fuente”*) y con las políticas de propiedad
  intelectual de CRAN sin adjudicar una licencia de software a una
  publicación oficial del Estado peruano.
