x <- gsBinomialExact(
  k = 3,
  theta = c(0.1, 0.2),
  n.I = c(36, 71, 107),
  a = c(2, 9, 17),
  b = c(13, 15, 18)
)

assert("plot.gsBinomialExact() renders each plot type", {
  (svg_snapshot(
    "plot.gsBinomialExact/plottype-default",
    plot.gsBinomialExact(x)
  ))
  (svg_snapshot(
    "plot.gsBinomialExact/plottype-1",
    plot.gsBinomialExact(x, plottype = 1)
  ))
  (svg_snapshot(
    "plot.gsBinomialExact/plottype-2",
    plot.gsBinomialExact(x, plottype = 2)
  ))
  (svg_snapshot(
    "plot.gsBinomialExact/plottype-3",
    plot.gsBinomialExact(x, plottype = 3)
  ))
  (svg_snapshot(
    "plot.gsBinomialExact/plottype-6",
    plot.gsBinomialExact(x, plottype = 6)
  ))
})
