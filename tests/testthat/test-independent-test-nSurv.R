################################################################################
## ADDITIONAL TEST SCENARIOs

## We use nSurvival() from the gsDesign package to validate the nSurv().
## This is done keeping in mind that nSurvival has been programmed
## independently and can be used for limited validations of nSurv()
testthat::test_that(
  desc = "Test nSurv() using nSurvival() from the gsDesign package : ",
  code = {
    ss2 <- nSurv(
      lambdaC = log(2) / 6, hr = .5, eta = log(2) / 40,
      T = 36, minfup = 12
    )
    
    ss1 <- nSurvival(
      lambda1 = log(2) / 6, lambda2 = log(2) / 12, eta = log(2) / 40,
      Ts = 36, Tr = 24
    )
    
    ## Compare ss2$n with ss1$n with tolerance of 1e-6
    testthat::expect_lte(
      object = abs(ss2$n - ss1$n),
      expected = 1e-6
    )
    
    ## Compare ss2$d with ss1$nEvents with tolerance of 1e-6
    testthat::expect_lte(
      object = abs(ss2$d - ss1$nEvents),
      expected = 1e-6
    )
  }
)



# vary accrual rate to obtain expected events and sample size
# The benchmark values have been obtained by creating an
# equivalent design in SAS 9.4 - Proc Seqdesign : SAS_nsurv_01.html
test_that(
  desc = "check expected # of events and expected sample size",
  code = {
    x <- nSurv(
      lambdaC = log(2) / 20, hr = .5, gamma = 1,
      T = 36, minfup = 12
    )
    # check expected # of events
    expect_lte(abs(x$d - 87.4793), 2)
    
    # check expected sample size
    expect_lte(abs(x$n - 197.1152), 2)
  }
)

# vary accrual duration to obtain expected events and sample size
# The benchmark values have been obtained by creating an
# equivalent design in SAS 9.4 - Proc Seqdesign : SAS_nsurv_01.html
test_that(
  desc = "check expected # of events and expected sample size",
  code = {
    x <- nSurv(
      lambdaC = log(2) / 20, hr = .5, gamma = 6,
      T = NULL, minfup = 12
    )
    # check expected # of events
    expect_lte(abs(x$d - 87.4793), 2)
    
    # check expected sample size
    expect_lte(abs(x$n - 182.1759), 2)
  }
)

# vary follow-up duration to obtain expected events and sample size
# The benchmark values have been obtained by creating an
# equivalent design in SAS 9.4- Proc Seqdesign : SAS_nsurv_01.html
test_that(
  desc = "check expected # of events and expected sample size",
  code = {
    x <- nSurv(
      lambdaC = log(2) / 20, hr = .5, gamma = 6,
      R = 25, T = NULL, minfup = NULL
    )
    # check expected # of events
    expect_lte(abs(x$d - 89.07848), 2)
    
    # check expected sample size
    expect_lte(abs(x$n - 149.861), 2)
  }
)

# vary follow-up duration to obtain power
# the benchmark values have been obtained by creating an
# equivalent design in East 6.5. The sample size used to
# create the design in East is taken from the output of
# nSurv() : TestnSurv_EastData_Des1.html.
# With method = "Schoenfeld", should get a good match with East 6.5.
# Note: previously T was adjusted; with new nSurv(), R is adjusted instead.
test_that(
  desc = "check computed events and power",
  code = {
    x <- nSurv(
      lambdaC = log(2) / 10, hr = .5, gamma = 4, T = 42,
      minfup = 30, beta = NULL, method = "Schoenfeld"
    )

    ## compare the expected # of events
    expect_lte(abs(x$d - 39.02121789), 1e-6)
    ## compare the power
    expect_lte(abs(x$power - 0.58120457), 1e-6)
  }
)
