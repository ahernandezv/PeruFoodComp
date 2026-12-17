# ==============================================================================
# 06_cran_check_and_pkgdown.R
# Builds the installable CRAN source tarball (.tar.gz), runs R CMD check
# --as-cran, verifies clean installation in an isolated library, writes the
# CRAN verification summary, and builds the pkgdown documentation site (docs/).
# ==============================================================================

options(encoding = "UTF-8")

pandoc_dir <- "C:/Program Files/RStudio/resources/app/bin/quarto/bin/tools"
rtools_usr <- "C:/rtools45/usr/bin"
rtools_x64 <- "C:/rtools45/x86_64-w64-mingw32.static.posix/bin"
extra_paths <- c(pandoc_dir, rtools_usr, rtools_x64)
extra_paths <- extra_paths[dir.exists(extra_paths)]
if (dir.exists(pandoc_dir)) {
  Sys.setenv(RSTUDIO_PANDOC = pandoc_dir)
}
if (length(extra_paths) > 0) {
  Sys.setenv(PATH = paste(c(extra_paths, Sys.getenv("PATH")), collapse = ";"))
}

# Avoid spurious clock-skew check calls against external time servers in sandboxed environments
Sys.setenv(`_R_CHECK_SYSTEM_CLOCK_` = "0")

cat("=== 0. UPDATING ROXYGEN DOCUMENTATION ===\n")
devtools::document()

cat("=== 1. BUILDING SOURCE TARBALL (.tar.gz) ===\n")
tarball <- pkgbuild::build(path = ".", dest_path = ".", vignettes = TRUE, quiet = FALSE)
cat("Built tarball:", tarball, "| Size (bytes):", file.info(tarball)$size, "\n")

cat("\n=== 2. RUNNING R CMD CHECK (--as-cran) ===\n")
has_latex <- nzchar(Sys.which("pdflatex"))
chk_args <- if (has_latex) c("--as-cran") else c("--as-cran", "--no-manual")
cat("pdflatex available:", has_latex, "| Check args:", paste(chk_args, collapse = " "), "\n")

chk <- rcmdcheck::rcmdcheck(
  path = tarball,
  args = chk_args,
  error_on = "never",
  check_dir = tempdir()
)

cat("\n=== R CMD CHECK SUMMARY ===\n")
cat("Errors  :", length(chk$errors), "\n")
if (length(chk$errors) > 0) print(chk$errors)
cat("Warnings:", length(chk$warnings), "\n")
if (length(chk$warnings) > 0) print(chk$warnings)
cat("Notes   :", length(chk$notes), "\n")
if (length(chk$notes) > 0) print(chk$notes)

saveRDS(
  list(
    tarball = basename(tarball),
    tarball_bytes = file.info(tarball)$size,
    has_latex = has_latex,
    args = chk_args,
    errors = chk$errors,
    warnings = chk$warnings,
    notes = chk$notes,
    stdout = chk$stdout
  ),
  file = "data-raw/processed/rcmdcheck_results.rds"
)

cat("\n=== 3. VERIFYING CLEAN INSTALLATION FROM TARBALL ===\n")
if ("PeruFoodComp" %in% loadedNamespaces()) {
  try(pkgload::unload("PeruFoodComp"), silent = TRUE)
}
clean_lib <- file.path(tempdir(), "clean_r_lib_perufoodcomp")
dir.create(clean_lib, recursive = TRUE, showWarnings = FALSE)
rcmd_bin <- file.path(R.home("bin"), "Rcmd.exe")
inst_out <- system2(
  rcmd_bin,
  args = c("INSTALL", "-l", shQuote(clean_lib), shQuote(tarball)),
  stdout = TRUE,
  stderr = TRUE
)
cat(paste(tail(inst_out, 5), collapse = "\n"), "\n")

# Verify execution from clean install in separate Rscript process
rscript_bin <- file.path(R.home("bin"), "Rscript.exe")
cmd_out <- system2(
  rscript_bin,
  args = c(
    "-e",
    shQuote(sprintf(
      '.libPaths(c("%s", .libPaths())); library(PeruFoodComp); stopifnot(nrow(food_data()) == 2228L, food_get("A 1")$energy_kcal == 351); cat("CLEAN_INSTALL_VERIFIED_OK\\n")',
      gsub("\\\\", "/", clean_lib)
    ))
  ),
  stdout = TRUE,
  stderr = TRUE
)
cat(paste(cmd_out, collapse = "\n"), "\n")
stopifnot(any(grepl("CLEAN_INSTALL_VERIFIED_OK", cmd_out)))

cat("\n=== 4. BUILDING / UPDATING PKGDOWN WEBSITE (docs/) ===\n")
if (file.exists("docs/index.html") && length(list.files("docs", pattern = "\\.html$", recursive = TRUE)) >= 85L) {
  pkgdown::build_reference(pkg = ".", topics = c("nutrient_info", "PeruFoodComp-package"))
} else {
  pkgdown::build_site(pkg = ".", preview = FALSE, override = list(destination = "docs"))
}
cat("pkgdown site ready in docs/ | HTML files:", length(list.files("docs", pattern = "\\.html$", recursive = TRUE)), "\n")
