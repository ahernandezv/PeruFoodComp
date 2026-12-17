# Export Food Composition or Analysis Tables with Mandatory Source Attribution

Exports any \`PeruFoodComp\` dataset or analysis result to Excel
(\`.xlsx\`), CSV (\`.csv\`), or R binary (\`.rds\`), automatically
attaching complete bibliographic attribution to the \*Tablas Peruanas de
Composicion de Alimentos 2023\* (INS/MINSA/CENAN), software metadata,
and institutional independence notice: - \*\*\`.xlsx\`\*\*: Creates a
multi-sheet workbook containing \`"Data"\`,
\`"Attribution_and_Credits"\`, and \`"Variable_Dictionary"\`. -
\*\*\`.csv\`\*\*: Writes a standard UTF-8 RFC-4180 \`.csv\` file
accompanied by a companion \`\<basename\>\_ATTRIBUTION.txt\` metadata
file in the same directory (when \`include_metadata = TRUE\`). -
\*\*\`.rds\`\*\*: Embeds \`attr(x, "tpca_attribution")\` inside the
serialized R object.

## Usage

``` r
data_export(
  data = NULL,
  path,
  format = c("auto", "xlsx", "csv", "rds"),
  include_metadata = TRUE
)
```

## Arguments

- data:

  Data frame / tibble to export (defaults to \[tpca2023\] if \`NULL\`).

- path:

  Target file path ending in \`.xlsx\`, \`.csv\`, or \`.rds\`.

- format:

  File format: \`"auto"\` (inferred from \`path\` extension),
  \`"xlsx"\`, \`"csv"\`, or \`"rds"\`.

- include_metadata:

  Logical; attach source attribution and dictionary metadata (default
  \`TRUE\`).

## Value

Invisibly returns the normalized \`path\` of the written file.

## Examples

``` r
tmp_xlsx <- tempfile(fileext = ".xlsx")
data_export(head(tpca2023, 10), path = tmp_xlsx)
file.exists(tmp_xlsx)
#> [1] TRUE
unlink(tmp_xlsx)
```
