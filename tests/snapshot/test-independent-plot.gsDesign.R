x <- gsDesign(k = 5, test.type = 2, n.fix = 100)
z <- gsSurv(
  k = 3,
  sfl = sfPower,
  sflpar = .5,
  lambdaC = log(2) / 6,
  hr = .5,
  eta = log(2) / 40,
  gamma = 1,
  T = 36,
  minfup = 12
)

assert("plot.gsDesign() renders each plot type with base graphics and ggplot2", {
  (svg_snapshot(
    "plot.gsDesign/plottype-1-base-true",
    plot.gsDesign(x, plottype = 1, base = TRUE)
  ))
  (svg_snapshot(
    "plot.gsDesign/plottype-1-base-false",
    plot.gsDesign(x, plottype = 1, base = FALSE)
  ))
  (svg_snapshot(
    "plot.gsDesign/plottype-power-base-false",
    plot.gsDesign(x, plottype = "power", base = FALSE)
  ))
  (svg_snapshot(
    "plot.gsDesign/plottype-2-base-true",
    plot.gsDesign(x, plottype = 2, base = TRUE)
  ))
  (svg_snapshot(
    "plot.gsDesign/plottype-3-base-true",
    plot.gsDesign(x, plottype = 3, base = TRUE)
  ))
  (svg_snapshot(
    "plot.gsDesign/plottype-4-base-false",
    plot.gsDesign(x, plottype = 4, base = FALSE)
  ))
  (svg_snapshot(
    "plot.gsDesign/plottype-4-base-true",
    plot.gsDesign(x, plottype = 4, base = TRUE)
  ))
  (svg_snapshot(
    "plot.gsDesign/plottype-5-base-true",
    plot.gsDesign(x, plottype = 5, base = TRUE)
  ))
  (svg_snapshot(
    "plot.gsDesign/plottype-6-base-false",
    plot.gsDesign(x, plottype = 6, base = FALSE)
  ))
  (svg_snapshot(
    "plot.gsDesign/plottype-6-base-true",
    plot.gsDesign(x, plottype = 6, base = TRUE)
  ))
  (svg_snapshot(
    "plot.gsDesign/plottype-7-base-true",
    plot.gsDesign(x, plottype = 7, base = TRUE)
  ))
})

assert("plot.gsDesign() renders gsSurv and one-sided designs", {
  (svg_snapshot(
    "plot.gsDesign/gssurv-base-true",
    plot.gsDesign(z, plottype = 2, base = TRUE)
  ))
  (svg_snapshot(
    "plot.gsDesign/gssurv-base-false",
    plot.gsDesign(z, plottype = 2, base = FALSE)
  ))
  y <- gsDesign(k = 5, test.type = 1, n.fix = 1)
  (svg_snapshot(
    "plot.gsDesign/test-type-1-plottype-2",
    plot.gsDesign(y, plottype = 2, base = TRUE)
  ))
})
