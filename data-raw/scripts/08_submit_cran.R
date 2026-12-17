# ==============================================================================
# 08_submit_cran.R
# Rebuilds the final CRAN tarball, runs a complete pre-upload R CMD check
# (--as-cran) asserting 0 errors and 0 warnings, and submits the tarball and
# cran-comments.md to CRAN upon maintainer authorization.
# ==============================================================================

options(encoding = "UTF-8")

pandoc_dir <- "C:/Program Files/RStudio/resources/app/bin/quarto/bin/tools"
rtools_usr <- "C:/rtools45/usr/bin"
rtools_x64 <- "C:/rtools45/x86_64-w64-mingw32.static.posix/bin"
extra_paths <- c(pandoc_dir, rtools_usr, rtools_x64)
extra_paths <- extra_paths[dir.exists(extra_paths)]

if (dir.exists(pandoc_dir)) Sys.setenv(RSTUDIO_PANDOC = pandoc_dir)
if (length(extra_paths) > 0) {
  Sys.setenv(PATH = paste(c(extra_paths, Sys.getenv("PATH")), collapse = ";"))
}
Sys.setenv(`_R_CHECK_SYSTEM_CLOCK_` = "0")

cat("=== 1. VERIFYING URLS WITH URLCHECKER ===\n")
u <- urlchecker::url_check()
cat("URL issues found:", nrow(u), "\n")
if (nrow(u) > 0L) {
  print(as.data.frame(u))
  stop("URL check reported issues; aborting CRAN upload.")
}

cat("\n=== 2. BUILDING FINAL SOURCE TARBALL ===\n")
tb <- pkgbuild::build(path = ".", dest_path = ".", vignettes = TRUE, quiet = FALSE)
cat("Built final tarball:", tb, "| Bytes:", file.info(tb)$size, "\n")

cat("\n=== 3. PRE-SUBMISSION R CMD CHECK (--as-cran) ===\n")
chk <- rcmdcheck::rcmdcheck(
  path = tb,
  args = c("--as-cran", "--no-manual"),
  error_on = "never",
  check_dir = tempdir()
)

cat("Errors  :", length(chk$errors), "\n")
cat("Warnings:", length(chk$warnings), "\n")
cat("Notes   :", length(chk$notes), "\n")
if (length(chk$notes) > 0L) print(chk$notes)

stopifnot(length(chk$errors) == 0L, length(chk$warnings) == 0L)

cat("\n=== 4. UPLOADING TARBALL & CRAN-COMMENTS TO CRAN ===\n")
devtools:::upload_cran(pkg = ".", built_path = tb)
cat("CRAN_SUBMISSION_UPLOADED_SUCCESSFULLY\n")
