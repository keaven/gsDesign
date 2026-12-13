library(testit)

# testit 1.3 can fall back to a previously installed release after an install
# failure. For local Rscript runs, install the checkout first and check the
# exit status. R CMD check and covr supply their own installed copies.
checking <- nzchar(Sys.getenv("_R_CHECK_PACKAGE_NAME_"))
if (!interactive() && !checking && !nzchar(Sys.getenv("R_COVR"))) {
  root <- if (file.exists("DESCRIPTION")) "." else ".."
  lib <- tempfile("gsDesign-lib-")
  dir.create(lib)
  log_file <- tempfile("gsDesign-install-")
  message("Installing the local gsDesign source for testing...")
  status <- system2(
    file.path(R.home("bin"), "R"),
    c("CMD", "INSTALL", "--no-help", "--no-test-load", "-l", shQuote(lib), root),
    stdout = log_file,
    stderr = log_file
  )
  if (status != 0L) {
    cat(readLines(log_file), sep = "\n")
    stop("Could not install the local gsDesign source. Tests were not run.")
  }
  # Load this copy explicitly so testit uses it for both test directories.
  ns <- loadNamespace("gsDesign", lib.loc = lib)
  installed <- normalizePath(file.path(lib, "gsDesign"))
  if (normalizePath(getNamespaceInfo(ns, "path")) != installed) {
    stop("Another copy of gsDesign is loaded. Run tests in a fresh R session.")
  }
}

test_pkg("gsDesign")

# Snapshots of printed output and plots can change across platforms and
# package versions, so R CMD check compares them only when NOT_CRAN is "true"
if (!checking || identical(Sys.getenv("NOT_CRAN"), "true")) {
  test_pkg("gsDesign", dir = "snapshot")
}
