# Informe de Verificación para CRAN (`CRAN_CHECK_REPORT.md`)

- **Paquete:** `PeruFoodComp`
- **Versión:** `0.1.0`
- **Archivo fuente evaluado:** `PeruFoodComp_0.1.0.tar.gz` (`719,797` bytes / ~0.69 MB, incluye las 11 viñetas compiladas y los 8 conjuntos de datos comprimidos con `xz`)
- **Entorno de evaluación:** R version 4.6.0 (2026-04-24 ucrt) sobre Windows 11 x64 (`x86_64-w64-mingw32`), `Rtools45` (`GCC 14.3.0`), Pandoc (vía RStudio Quarto Tools)

---

## 1. Resumen de Resultados (`R CMD check --as-cran`)

| Categoría | Resultado | Objetivo CRAN | Estado |
|---|---:|---:|---|
| **Errors** | **0** | 0 | Cumplido |
| **Warnings** | **0** | 0 | Cumplido |
| **Notes técnicas** | **0** | 0 | Cumplido |
| **Note administrativa (`New submission`)** | **1** | Estándar en envíos nuevos | Documentada en `cran-comments.md` |

Detalle literal de la única nota informativa de `--as-cran`:
```text
* checking CRAN incoming feasibility ... NOTE
Maintainer: 'Akram Hernández-Vásquez <akram.hernandez@perufoodcomp.org>'
New submission
```

---

## 2. Lista de Verificación de Requisitos CRAN (Sección 13)

1. **Disponibilidad del nombre `PeruFoodComp`:** Verificado frente a los `26,056` paquetes vigentes en CRAN (`0` colisiones exactas y `0` colisiones insensibles a mayúsculas/minúsculas).
2. **Validez de `DESCRIPTION` y uso estricto de comillas simples (criterio de revisión manual CRAN):**
   - `Title` no contiene comillas simples innecesarias (`Peruvian Food Composition Data and Analysis Tools`).
   - En `Description`, las comillas simples se reservan **exclusivamente** para nombres de paquetes o software externos (`'ggplot2'` y `'Shiny'`), eliminando comillas simples alrededor de nombres institucionales, siglas o títulos bibliográficos (`Tablas Peruanas de Composicion de Alimentos`, `Instituto Nacional de Salud`, `Ministerio de Salud del Peru`, `Centro Nacional de Alimentacion, Nutricion y Vida Saludable`, `INS`, `MINSA`, `CENAN`) y evitando repetir el nombre del propio paquete.
3. **Política de no escritura por defecto en el espacio del usuario y no mutación del entorno global:**
   - Ninguna función del paquete tiene rutas de escritura o directorios de caché por defecto en el directorio de trabajo o directorio personal del usuario (`~`, `getwd()`, `rappdirs`, `R_user_dir`). La única función de exportación ([data_export()](file:///c:/Users/akram_hernandez/Dropbox/Publicaciones/DOFILES/Paquetes_R/PeruFoodComp/R/data_quality.R)) exige que el usuario suministre explícitamente el argumento obligatorio `path`.
   - Todos los ejemplos, viñetas y pruebas unitarias operan en memoria sobre `tpca2023` o escriben exclusivamente dentro de `tempdir()` limpiando sus archivos/directorios temporales al salir mediante `unlink()` / `on.exit(..., add = TRUE)` (`checking for detritus in the temp directory ... OK`).
   - Ninguna función modifica `options()`, `par()`, `setwd()` ni `.GlobalEnv$.Random.seed` sin restaurarlos mediante `on.exit()` (`food_cluster()` preserva intacto `.Random.seed` del usuario y `run_dashboard()` utiliza un entorno interno del paquete en lugar de `shinyOptions()` globales).
4. **Dependencias correctamente declaradas:** `Depends: R (>= 4.1.0)`; 13 paquetes no base estrictamente utilizados e importados en `NAMESPACE` (`bslib`, `dplyr`, `DT`, `ggplot2`, `openxlsx`, `plotly`, `readxl`, `rlang`, `shiny`, `stringi`, `tibble`, `tidyr`, `viridisLite`), muy por debajo del umbral de 20 dependencias de CRAN; `Suggests` limitado a `knitr`, `rmarkdown`, `testthat (>= 3.0.0)`.
4. **Compatibilidad de licencias y redistribución de datos:** `MIT + file LICENSE` aplicado exclusivamente al software; autorización oficial expresa del INS/MINSA verificada en la página 2 del PDF (*"Se autoriza su reproducción total o parcial, siempre y cuando se cite la fuente"*) documentada en `inst/COPYRIGHTS`, `inst/ATTRIBUTION`, `inst/CITATION` y `LICENSE.md`.
5. **Tamaño del paquete:** `data/` ocupa `103,232` bytes (`0.10 MB`); `PeruFoodComp_0.1.0.tar.gz` ocupa `719,797` bytes (`0.69 MB`), muy inferior al límite de `5 MB` de CRAN. Los archivos pesados de desarrollo (`archivos_fuente/`, `data-raw/`, `audit/`, `docs/`, `manuscript/`) están excluidos mediante `.Rbuildignore`.
6. **Codificación UTF-8 y caracteres ASCII en `R/`:** `Encoding: UTF-8`; todos los archivos `.R` contienen código 100% ASCII puro con secuencias Unicode `\uXXXX` (`tools::showNonASCIIfile()` reporta `0` líneas en todos los scripts de `R/`).
7. **Ausencia de rutas absolutas y escritura segura:** Ninguna función distribuida emplea rutas locales fijas; todos los ejemplos y pruebas escriben exclusivamente en `tempdir()` y limpian sus archivos temporales (`checking for detritus in the temp directory ... OK`).
8. **Documentación, ejemplos y viñetas:** 100% de funciones y datos documentados en `man/*.Rd` con ancho de línea `< 100` caracteres; todos los ejemplos ejecutados (`21s`, `OK`); 11 viñetas compiladas y re-verificadas (`47s`, `OK`).
9. **Pruebas automatizadas:** `tests/testthat.R` ejecutado dentro de `R CMD check` (`211` pruebas superadas, `0` fallos).
10. **Instalación limpia verificada:** `PeruFoodComp_0.1.0.tar.gz` instalado desde cero mediante `R CMD INSTALL -l` en una biblioteca temporal aislada y ejecutado en un subproceso independiente de R (`CLEAN_TARBALL_INSTALL_OK`).

---

## 3. Acciones Previas Recomendadas Antes del Envío Oficial (Solo con Autorización del Mantenedor)

1. Confirmar o actualizar en `DESCRIPTION` (`Authors@R`) la dirección de correo electrónico institucional o personal definitiva de Akram Hernández-Vásquez para recibir el mensaje de confirmación de CRAN.
2. Ejecutar una verificación adicional con distribución LaTeX activa (`win-builder.r-project.org` o GitHub Actions `R-CMD-check.yaml`) para validar también la compilación PDF del manual de referencia sin `--no-manual`.
3. **Nota de cumplimiento:** Conforme a las instrucciones del proyecto, el paquete **no** ha sido enviado ni publicado en CRAN ni en GitHub.
