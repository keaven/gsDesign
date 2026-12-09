library(testit)
test_pkg("gsDesign")

# Snapshots of printed output and plots can change across platforms and
# package versions, so R CMD check compares them only when NOT_CRAN is "true"
if (
  !nzchar(Sys.getenv("_R_CHECK_PACKAGE_NAME_")) ||
    identical(Sys.getenv("NOT_CRAN"), "true")
) {
  test_pkg("gsDesign", dir = "snapshot")
}
