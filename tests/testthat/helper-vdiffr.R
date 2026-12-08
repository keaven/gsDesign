# vdiffr only compares SVG snapshots when not on CRAN, but it renders and
# writes the SVG before deciding to skip. Skip first so CRAN does not spend
# check time drawing plots whose snapshots are never compared. The snapshot
# is announced before skipping, as vdiffr does, so skipped runs keep it.
expect_plot_snapshot <- function(title, fig, ...) {
  name <- gsub("[^a-z0-9]", "-", tolower(title))
  name <- gsub("--+", "-", name)
  name <- gsub("^-|-$", "", name)
  testthat::local_edition(3)
  testthat::announce_snapshot_file(name = paste0(name, ".svg"))
  testthat::skip_on_cran()
  testthat::skip_if_not_installed("vdiffr")
  vdiffr::expect_doppelganger(title, fig, ...)
}
