assert("plotHR() renders approximate hazard ratio bounds", {
  x <- gsSurv(lambdaC = 0.2, hr = 0.5, eta = 0.1, T = 2, minfup = 1.5)
  (svg_snapshot("plotHR/default", plotHR(x)))
})
