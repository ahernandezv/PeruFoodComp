## Test environments

* Local Windows 11 x64 (build 26300), R 4.6.0 (2026-04-24 ucrt), Rtools45 (`gcc.exe 14.3.0`)
* GitHub Actions CI configuration prepared in `.github/workflows/R-CMD-check.yaml` for `ubuntu-latest` (oldrel-1, release, devel), `macos-latest` (release), and `windows-latest` (release).

## R CMD check results

`rcmdcheck::rcmdcheck("PeruFoodComp_0.1.0.tar.gz", args = c("--as-cran", "--no-manual"))`

0 errors | 0 warnings | 1 note

* **NOTE (`checking CRAN incoming feasibility ... New submission`):**
  This is the first submission of `PeruFoodComp` to CRAN.
  - Package name availability was verified against all 26,056 CRAN packages (`FALSE` exact and case-insensitive collisions).
  - Note on `--no-manual`: Local check ran with `--no-manual` because a local LaTeX (`pdflatex`) distribution is not installed on this workstation; all `.Rd` files passed `Rd` syntax, cross-reference, metadata, usage, and `< 100`-character line-width checks cleanly.
  - Note for maintainer prior to CRAN upload: Confirm or update the maintainer contact email address in `DESCRIPTION` (`Authors@R`) so CRAN's automated confirmation link reaches the active inbox.

## Data redistribution and copyright compliance

* The software implementation (`R/`, `inst/shiny/`, `tests/`, `vignettes/`) is authored by Akram Hernández-Vásquez under the `MIT` license.
* The bundled nutritional composition datasets (`data/*.rda`, 103 KB `xz`-compressed) derive from the public-sector publication *Tablas peruanas de composición de alimentos* (11th digital edition, 2023 / reproduced March 2025; ISBN `978-612-310-178-7`), authored by María Mercedes Reyes García, Víctor Iván Gómez Sánchez Prieto, and Cecilia Mirtha Espinoza Barrientos (`role = "dtc"` in `Authors@R`), and published free of charge by the Instituto Nacional de Salud (`INS`) and Ministerio de Salud del Perú (`MINSA`) (`role = "cph"` in `Authors@R`) at <https://www.ins.gob.pe>.
* Page 2 of the official publication expressly authorizes total or partial reproduction and distribution provided the source is cited (*"La versión electrónica de este documento se encuentra disponible en forma gratuita en www.ins.gob.pe. Se autoriza su reproducción total o parcial, siempre y cuando se cite la fuente"*). Full attribution and non-endorsement notices are documented in `DESCRIPTION`, `inst/CITATION`, `inst/ATTRIBUTION`, `inst/COPYRIGHTS`, and all dataset `.Rd` manuals.
