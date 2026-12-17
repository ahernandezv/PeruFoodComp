# ==============================================================================
# 05_test_and_readme.R
# Renders README.Rmd -> README.md with executed examples and runs the complete
# testthat validation suite.
# ==============================================================================

options(encoding = "UTF-8")

pandoc_dir <- "C:/Program Files/RStudio/resources/app/bin/quarto/bin/tools"
if (dir.exists(pandoc_dir)) {
  Sys.setenv(RSTUDIO_PANDOC = pandoc_dir)
}

cat("=== 1. DOCUMENTING & LOADING PACKAGE ===\n")
devtools::document()
devtools::load_all()

cat("\n=== 2. RENDERING README.Rmd -> README.md ===\n")
rmarkdown::render("README.Rmd", output_file = "README.md", quiet = TRUE)
if (file.exists("README.html")) unlink("README.html")
cat("README.md generated (", file.info("README.md")$size, "bytes)\n")

cat("\n=== 3. RUNNING AUTOMATED TESTTHAT SUITE ===\n")
res <- devtools::test()
df_res <- as.data.frame(res)
cat(sprintf(
  "\nTESTTHAT TOTALS -> Passed: %d | Failed: %d | Warnings: %d | Skipped: %d | Errors: %d\n",
  sum(df_res$passed),
  sum(df_res$failed),
  sum(df_res$warning),
  sum(df_res$skipped),
  sum(as.integer(df_res$error))
))

if (sum(df_res$failed) > 0L || sum(as.integer(df_res$error)) > 0L) {
  stop("One or more testthat tests failed!")
}
