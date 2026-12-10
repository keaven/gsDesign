#################################################
# Test plotHR function
#################################################

## For comparing floating-point numbers, an exact match cannot be expected.
## For such test cases,the tolerance is set to 1e-6 (= 0.000001), a sufficiently
## low value.

xgs <- gsSurv(lambdaC = 0.2, hr = 0.5, eta = 0.1, T = 2, minfup = 1.5)
pltobj <- plotHR(xgs)

nexp <- xgs$n.I
assert("checking number of events", {
  nobs <- subset(pltobj$data, Bound == "Upper")$N
  (abs(nobs[1] - nexp[1]) <= 1e-6)
  (abs(nobs[2] - nexp[2]) <= 1e-6)
  (abs(nobs[3] - nexp[3]) <= 1e-6)
})

HRUobs <- subset(pltobj$data, Bound == "Upper")$Z
HRUexp <- zn2hr(z = xgs$upper$bound, n = nexp)
assert("Check HR for upper boundary.", {
  (abs(HRUobs[1] - HRUexp[1]) <= 1e-6)
  (abs(HRUobs[2] - HRUexp[2]) <= 1e-6)
  (abs(HRUobs[3] - HRUexp[3]) <= 1e-6)
})

HRLobs <- subset(pltobj$data, Bound == "Lower")$Z
HRLexp <- zn2hr(z = xgs$lower$bound, n = nexp)
assert("Check HR for Lower boundary.", {
  (abs(HRLobs[1] - HRLexp[1]) <= 1e-6)
  (abs(HRLobs[2] - HRLexp[2]) <= 1e-6)
  (abs(HRLobs[3] - HRLexp[3]) <= 1e-6)
})
