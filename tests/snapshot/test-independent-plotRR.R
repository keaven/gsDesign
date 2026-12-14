assert("plotRR() renders approximate relative risk bounds", {
  (svg_snapshot("plotRR/default", plotRR(gsDesign())))
})
