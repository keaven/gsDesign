# Testing summary.gsDesign function for different functions and test.types.

#checking non numeric value in minfup
assert("Test gsDesign summary for gsSurv - error", {
  (has_error(summary.gsDesign(gsSurv(
    lambdaC = .2,
    hr = .4,
    eta = .2,
    T = 2,
    minfup = "a"
  ))))
})

# checking error for lambdaC = NULL.
assert("Test gsDesign summary for gsSurv - error - nlambda ", {
  (has_error(summary.gsDesign(gsSurv(
    lambdaC = NULL,
    hr = .4,
    eta = .2,
    T = 2,
    minfup = 1.5
  ))))
})
