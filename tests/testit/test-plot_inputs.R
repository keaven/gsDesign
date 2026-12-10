assert("test.plot.gsDesign.plottype", {
  (has_error(plot.gsDesign(plottype = "abc")))
  (has_error(plot.gsDesign(plottype = 0)))
  (has_error(plot.gsDesign(plottype = 8)))
  (has_error(plot.gsDesign(plottype = rep(2, 2))))
})

assert("test.plot.gsProbability.plottype", {
  (has_error(plot.gsProbability(plottype = "abc")))
  (has_error(plot.gsProbability(plottype = 0)))
  (has_error(plot.gsProbability(plottype = 8)))
  (has_error(plot.gsProbability(plottype = rep(2, 2))))
})
