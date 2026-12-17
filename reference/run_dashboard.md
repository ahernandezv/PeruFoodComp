# Launch the Interactive PeruFoodComp Explorer Shiny Dashboard

Launches \*\*PeruFoodComp Explorer\*\*, a modern, responsive, bilingual
(\`ES\`/\`EN\`) Shiny application built on \`bslib\` that exposes all 11
modules of \`PeruFoodComp\`: 1. Overview 2. Food Explorer 3. Nutrient
Calculator 4. Food Comparison 5. Nutrient Ranking 6. Recipe Builder 7.
Dietary Assessment (\`R24h\` / Food Records / Survey upload & linkage)
8. Food Analytics (Descriptive stats, Correlations, PCA, Clustering) 9.
Data Quality & PDF Audit Results 10. Data Download (CSV, Excel, RDS,
Dictionary, Citation, Metadata) 11. About and Credits (INS/MINSA/CENAN
attribution & independence notice)

All dietary files uploaded in Module 7 are processed strictly locally in
the user's R session with zero telemetry or external data transmission.

## Usage

``` r
run_dashboard(
  lang = c("es", "en"),
  launch.browser = interactive(),
  port = NULL,
  host = "127.0.0.1",
  return_app = FALSE
)
```

## Arguments

- lang:

  Initial interface language: \`"es"\` (Spanish, default) or \`"en"\`
  (English). Can also be toggled live inside the dashboard navbar.

- launch.browser:

  Logical; open in default web browser (defaults to \`interactive()\`).

- port:

  Optional integer TCP port for \`shiny::runApp()\`.

- host:

  IPv4 bind address (default \`"127.0.0.1"\`).

- return_app:

  Logical; if \`TRUE\`, returns the \`shiny.appobj\` without blocking
  (useful for automated testing and embedding). Default \`FALSE\`.

## Value

Invisibly runs the Shiny app (or returns a \`shiny.appobj\` when
\`return_app = TRUE\`).

## Examples

``` r
if (interactive()) {
  run_dashboard()
}
```
