##tEventsIA checked using nEventsIA

assert("Test: output validation ", {
  x <- gsSurv(
    k = 4,
    sfl = sfPower,
    sflpar = .5,
    lambdaC = log(2) / 6,
    hr = .5,
    eta = log(2) / 40,
    gamma = 1,
    T = 36,
    minfup = 12
  )
  nevent <- nEventsIA(tIA = 30.0, x)
  timing1 <- (nevent / (x$eDC + x$eDE)[4])

  (abs(tEventsIA(x, timing = timing1)$T - 30.0) <= 1e-6)
})
