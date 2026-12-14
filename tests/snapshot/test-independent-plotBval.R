assert("plotBval() renders B-value bounds", {
  (svg_snapshot(
    "plotBval/default",
    plotBval(gsDesign(k = 5, test.type = 2, n.fix = 800))
  ))
})
