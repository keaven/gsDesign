#################################################
# Test plotRR function
#################################################

## For comparing floating-point numbers, an exact match cannot be expected.
## For such test cases,the tolerance is set to 1e-6 (= 0.000001), a sufficiently
## low value.

x <- gsDesign()
pltobj <- plotRR(x)

assert("check the sample size", {
  nplot <- subset(pltobj$data, Bound == "Upper")$N
  (abs(nplot[1] - x$n.I[1]) <= 1e-6)
  (abs(nplot[2] - x$n.I[2]) <= 1e-6)
  (abs(nplot[3] - x$n.I[3]) <= 1e-6)
})

rlow <- subset(pltobj$data, Bound == "Lower")$Z
expectedlow <- exp(gsDelta(z = x$lower$bound, i = 1:x$k, x))
assert("check relative risk (RR) value for lower boundary", {
  (abs(rlow[1] - expectedlow[1]) <= 1e-6)
  (abs(rlow[2] - expectedlow[2]) <= 1e-6)
  (abs(rlow[3] - expectedlow[3]) <= 1e-6)
})

rup <- subset(pltobj$data, Bound == "Upper")$Z
expectedup <- exp(gsDelta(z = x$upper$bound, i = 1:x$k, x))
assert("check relative risk (RR) value for Upper boundary", {
  (abs(rup[1] - expectedup[1]) <= 1e-6)
  (abs(rup[2] - expectedup[2]) <= 1e-6)
  (abs(rup[3] - expectedup[3]) <= 1e-6)
})
