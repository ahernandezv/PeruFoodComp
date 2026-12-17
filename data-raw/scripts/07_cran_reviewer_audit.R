# ==============================================================================
# 07_cran_reviewer_audit.R
# Automated pre-submission audit for CRAN manual-reviewer policies (Leonie Gamer
# / CRAN incoming manual review checklist):
# 1. Single quotes in Title and Description (only software/package/API names)
# 2. Zero default writes to user home/working filespace; tempdir() + cleanup
# 3. No un-restored global options, par(), setwd(), or .Random.seed mutations
# 4. Every exported function/method Rd has \value; no unjustified \dontrun{}
# 5. No T/F shorthand booleans
# ==============================================================================

options(encoding = "UTF-8")

cat("=== 1. CHECKING SINGLE QUOTES IN DESCRIPTION ===\n")
desc <- read.dcf("DESCRIPTION")
cat("Title:", desc[1, "Title"], "\n\n")
cat("Description:\n", desc[1, "Description"], "\n\n")
sq_title <- regmatches(desc[1, "Title"], gregexpr("'[^']+'", desc[1, "Title"]))[[1]]
sq_desc  <- regmatches(desc[1, "Description"], gregexpr("'[^']+'", desc[1, "Description"]))[[1]]
cat("Single-quoted tokens in Title:", if (length(sq_title) == 0) "<none>" else paste(sq_title, collapse = ", "), "\n")
cat("Single-quoted tokens in Description:", if (length(sq_desc) == 0) "<none>" else paste(sq_desc, collapse = ", "), "\n\n")

patterns <- paste(
  c("write", "save", "ggsave", "dir\\.create", "file\\.create", "file\\.copy",
    "unlink", "rappdirs", "R_user_dir", "setwd", "getwd", "Sys\\.setenv",
    "options\\(", "shinyOptions", "par\\(", "set\\.seed", "dontrun",
    "\\bT\\b", "\\bF\\b"),
  collapse = "|"
)

scan_dir <- function(dir_path, pat_ext) {
  cat(sprintf("=== 2. SCANNING %s ===\n", dir_path))
  files <- list.files(dir_path, pattern = pat_ext, recursive = TRUE, full.names = TRUE)
  for (f in files) {
    ln <- readLines(f, warn = FALSE)
    hits <- grep(patterns, ln)
    if (length(hits) > 0) {
      for (h in hits) {
        cat(sprintf("  %s:%d: %s\n", f, h, trimws(ln[h])))
      }
    }
  }
}

scan_dir("R", "\\.R$")
scan_dir("vignettes", "\\.Rmd$")
scan_dir("tests", "\\.R$")
scan_dir("inst/shiny", "\\.R$")

cat("\n=== 3. CHECKING Rd FILES FOR \\value AND \\dontrun ===\n")
rd_files <- list.files("man", pattern = "\\.Rd$", full.names = TRUE)
missing_val <- character(0)
has_dontrun <- character(0)
for (f in rd_files) {
  txt <- paste(readLines(f, warn = FALSE), collapse = "\n")
  has_val <- grepl("\\\\value\\{", txt)
  is_data_or_pkg <- grepl("\\\\docType\\{data\\}|PeruFoodComp-package|^tpca", basename(f))
  if (!has_val && !is_data_or_pkg) missing_val <- c(missing_val, f)
  if (grepl("\\\\dontrun", txt)) has_dontrun <- c(has_dontrun, f)
}
cat("Rd files missing \\value:", if (length(missing_val) == 0) "0 (OK)" else paste(missing_val, collapse = ", "), "\n")
cat("Rd files with \\dontrun:", if (length(has_dontrun) == 0) "0 (OK)" else paste(has_dontrun, collapse = ", "), "\n")
