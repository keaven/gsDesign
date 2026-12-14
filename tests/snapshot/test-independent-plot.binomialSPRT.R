x <- binomialSPRT(
  p0 = 0.05,
  p1 = 0.25,
  alpha = 0.1,
  beta = 0.15,
  minn = 10,
  maxn = 35
)

assert("plot.binomialSPRT() renders the default and plottype 1", {
  (svg_snapshot("plot.binomialSPRT/default", plot.binomialSPRT(x)))
  (svg_snapshot(
    "plot.binomialSPRT/plottype-1",
    plot.binomialSPRT(x, plottype = 1)
  ))
})
