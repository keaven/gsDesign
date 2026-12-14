#----------------------------------
### Testing  gsSurv function
#----------------------------------

# Test gsSurv for group sequential design (vary accrual rate to obtain power)
# Benchmark values have been obtained from East 6.5- benhcmark/gsSurv.cywx
# The tolerance for these test cases has been set to 2 after agreeing upon the
# differences with Keaven. The differences are owing to slightly different variance
# estimates used in computations in different softwares.

assert("Test gsSurv group sequential design (vary accrual rate to obtain power) Benchmark values have been obtained from East 6.5 : gsSurv.cywx", {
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

  y <- x$eDC + x$eDE

  (abs(y[1] - 29.1514896) <= 2)

  (abs(y[2] - 58.3029792) <= 2)

  (abs(y[3] - 87.4544688) <= 2)

  (abs(y[4] - 116.6059584) <= 2)
})
