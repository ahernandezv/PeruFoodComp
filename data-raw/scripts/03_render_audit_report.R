# ==============================================================================
# 03_render_audit_report.R
# Renders audit/audit_report.html and copies compact audit overview to
# inst/extdata/audit_overview.csv for the PeruFoodComp Explorer Shiny dashboard.
# ==============================================================================

options(encoding = "UTF-8")

pandoc_dir <- "C:/Program Files/RStudio/resources/app/bin/quarto/bin/tools"
if (dir.exists(pandoc_dir)) {
  Sys.setenv(RSTUDIO_PANDOC = pandoc_dir)
}

rmarkdown::render(
  input       = "audit/audit_report.Rmd",
  output_file = "audit_report.html",
  output_dir  = "audit",
  quiet       = TRUE,
  envir       = new.env(parent = globalenv())
)

# Export compact summary for Shiny Data Quality tab (tiny ~4 KB CSV in inst/extdata)
disc <- read.csv("audit/data_discrepancies.csv", fileEncoding = "UTF-8", stringsAsFactors = FALSE)
disc_non_ieee <- disc[disc$discrepancy_type != "Excel IEEE-754 floating-point artifact", ]
# Keep summary counts + sample/key anomalies so package size stays tiny
disc_summary <- as.data.frame(table(
  discrepancy_type = disc$discrepancy_type,
  action_taken = disc$action_taken
), stringsAsFactors = FALSE)
disc_summary <- disc_summary[disc_summary$Freq > 0, ]
names(disc_summary)[3] <- "n_records"
disc_summary <- disc_summary[order(-disc_summary$n_records), ]

write.csv(disc_summary, "inst/extdata/audit_discrepancy_summary.csv", row.names = FALSE, fileEncoding = "UTF-8")

# Also export the non-proximate-bulk anomalies (energy, carb>total, dup names, large Atwater) for interactive inspection
key_anomalies <- disc_non_ieee[
  disc_non_ieee$discrepancy_type %in% c(
    "Energy unit conversion inconsistency (kcal vs kJ)",
    "Available carbohydrates exceed total carbohydrates",
    "Duplicate food name across distinct official codes",
    "Large divergence (>35 kcal and >20%) between reported energy_kcal and general Atwater estimate"
  ),
]
write.csv(key_anomalies, "inst/extdata/audit_flagged_records.csv", row.names = FALSE, fileEncoding = "UTF-8")

cat("Rendered audit/audit_report.html and exported inst/extdata/audit_*.csv!\n")
