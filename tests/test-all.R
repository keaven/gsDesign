library(testit)

# testit (<= 1.3.4) reports "Failed." when it cannot install the source package
# and then tests a previously installed gsDesign, if there is one. Stop instead.
withCallingHandlers(
  test_pkg("gsDesign"),
  message = function(m) {
    if (identical(conditionMessage(m), "Failed.\n")) {
      stop(
        "Could not install gsDesign, so no tests were run. ",
        "pkgload::load_all() shows the error.",
        call. = FALSE
      )
    }
  }
)

# Snapshots of printed output and plots can change across platforms and
# package versions, so R CMD check compares them only when NOT_CRAN is "true"
if (
  !nzchar(Sys.getenv("_R_CHECK_PACKAGE_NAME_")) ||
    identical(Sys.getenv("NOT_CRAN"), "true")
) {
  # testit (<= 1.3.4) adds the output that a code block in a Markdown snapshot
  # is missing and passes. As for SVG snapshots, creating a snapshot requires
  # `--update`. local() keeps these variables out of reach of the tests.
  local({
    path <- if (dir.exists("snapshot")) "snapshot" else "tests/snapshot"
    md <- list.files(path, "^test-.+[.]md$", full.names = TRUE)
    old <- tools::md5sum(md)
    test_pkg("gsDesign", dir = "snapshot")
    added <- md[tools::md5sum(md) != old]
    if (length(added) && !"--update" %in% commandArgs(TRUE)) {
      stop(
        "Missing snapshot output was added to ",
        paste(added, collapse = ", "),
        ". Review it and run the tests again.",
        call. = FALSE
      )
    }
  })
}
