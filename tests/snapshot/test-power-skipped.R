assert("power plots of designs with skipped bounds keep the original analysis labels", {
  x <- gsDesign(testLower = c(TRUE, FALSE, FALSE))
  (svg_snapshot(
    "power-skipped/futility-only-at-analysis-1",
    plot(x, plottype = "power")
  ))
  x <- gsDesign(
    testUpper = c(FALSE, TRUE, TRUE),
    testLower = c(TRUE, FALSE, FALSE)
  )
  (svg_snapshot(
    "power-skipped/mixed-skipped-efficacy-and-futility",
    plot(x, plottype = "power")
  ))
})
