x <- gsDesign(k = 5, test.type = 2, n.fix = 100)
y <- gsProbability(
  k = 5,
  theta = seq(0, .5, .025),
  x$n.I,
  x$lower$bound,
  x$upper$bound
)

assert("plot.gsProbability() renders each plot type with base graphics and ggplot2", {
  (svg_snapshot(
    "plot.gsProbability/plottype-1-base-true",
    plot.gsProbability(y, plottype = 1, base = TRUE)
  ))
  (svg_snapshot(
    "plot.gsProbability/plottype-1-base-false",
    plot.gsProbability(y, plottype = 1, base = FALSE)
  ))
  (svg_snapshot(
    "plot.gsProbability/plottype-power-base-false",
    plot.gsProbability(y, plottype = "power", base = FALSE)
  ))
  (svg_snapshot(
    "plot.gsProbability/plottype-2-base-true",
    plot.gsProbability(y, plottype = 2, base = TRUE)
  ))
  (svg_snapshot(
    "plot.gsProbability/plottype-4-base-false",
    plot.gsProbability(y, plottype = 4, base = FALSE)
  ))
  (svg_snapshot(
    "plot.gsProbability/plottype-4-base-true",
    plot.gsProbability(x, plottype = 4, base = TRUE)
  ))
  (svg_snapshot(
    "plot.gsProbability/plottype-6-base-false",
    plot.gsProbability(y, plottype = 6, base = FALSE)
  ))
  (svg_snapshot(
    "plot.gsProbability/plottype-6-base-true",
    plot.gsProbability(y, plottype = 6, base = TRUE)
  ))
  (svg_snapshot(
    "plot.gsProbability/plottype-7-base-true",
    plot.gsProbability(y, plottype = 7, base = TRUE)
  ))
})
