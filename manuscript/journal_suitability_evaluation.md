# Target Journal Suitability Evaluation for `PeruFoodComp`

This note evaluates candidate peer-reviewed journals across **scientific software**, **food composition & nutrition**, **data science**, and **nutritional epidemiology** based strictly on editorial scope, article formats, and open-science requirements (no bibliometric indicators are invented or extrapolated).

---

## 1. Scientific Software Journals

### A. *Journal of Open Source Software* (JOSS)
- **Fit:** Very high for a concise software paper focused on `Statement of Need`, CRAN-compliant architecture, automated `testthat` verification, CI workflows, and open-source licensing.
- **Adaptation notes:** JOSS submissions require a public Git repository (e.g., GitHub) with an OSI-approved software license (`MIT`) and a short `paper.md` (~1,000–1,500 words). Sections 1–2, 5–8, and 12–16 of `manuscript_PeruFoodComp.md` map directly onto the JOSS review checklist once the maintainer authorizes hosting on GitHub/CRAN.

### B. *SoftwareX* or *Software Impacts*
- **Fit:** Strong fit for full-length scientific software papers highlighting both the R analytical engine and the interactive bilingual `PeruFoodComp Explorer` Shiny application, reproducible data auditing, and public-health nutrition applications.
- **Adaptation notes:** Requires structured software metadata table (version, license, language, repository link) already included in Section 12 of the manuscript draft.

### C. *The R Journal*
- **Fit:** Strong fit if framing the methodological contributions around programmatic food composition auditing, handling stratified survey preparations, collinearity-safe compositional multivariate workflows, and dietary recall linkage in R.
- **Adaptation notes:** Requires formatting with the `rjtools` R Markdown template and prior publication on CRAN or Bioconductor.

---

## 2. Food Composition and Human Nutrition Journals

### D. *Journal of Food Composition and Analysis* (JFCA)
- **Fit:** Premier thematic alignment with FAO/INFOODS standards, national food composition table standardization, cell-level auditing of official tables (IEEE-754 cleanup, energy `kcal`/`kJ` and carbohydrate mass-balance diagnostics), and computerized food composition tools.
- **Adaptation notes:** Expand Section 4 (*Data Processing and Standardization*) and Section 8 (*Validation and Quality Assurance*) with summary tables from `audit/audit_summary.xlsx`, emphasizing how software auditing strengthens national food composition infrastructure while preserving official INS/CENAN authorship.

### E. *Public Health Nutrition* or *Nutrients*
- **Fit:** Well suited if pairing the software presentation with an empirical demonstration on a Peruvian publicly available dietary dataset or household consumption survey, showcasing `food_match()`, `intake_calculate()`, and `intake_sources()`.

---

## 3. Regional Public Health & Epidemiology Journals

### F. *Revista Peruana de Medicina Experimental y Salud Pública* (RPMESP)
- **Fit:** High direct impact for the Peruvian clinical, nutritional, and public-health research community (published in Spanish and English, diamond open access). Note that RPMESP is published by the Instituto Nacional de Salud (INS); the explicit declaration of independent authorship and full recognition of CENAN/INS primary authors in `PeruFoodComp` aligns transparently with academic ethics.
