assert("plotgsZ() renders Z-value bounds", {
  (svg_snapshot(
    "plotgsZ/default",
    plotgsZ(gsDesign(k = 5, test.type = 2, n.fix = 800))
  ))
})
