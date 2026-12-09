#################################################
# Test plotgsZ function
#################################################
## For comparing floating-point numbers, an exact match cannot be expected.
## For such test cases,the tolerance is set to 1e-6 (= 0.000001), a sufficiently
## low value.

x <- gsDesign(k = 5, test.type = 2, n.fix = 800)

pltobj <- plotgsZ(x)

assert("check the sample size", {
  nplot <- subset(pltobj$data, Bound == "Upper")$N
  (all.equal(nplot, x$n.I))
  (abs(nplot[1] - x$n.I[1]) <= 1e-6)
  (abs(nplot[2] - x$n.I[2]) <= 1e-6)
  (abs(nplot[3] - x$n.I[3]) <= 1e-6)
  (abs(nplot[4] - x$n.I[4]) <= 1e-6)
  (abs(nplot[5] - x$n.I[5]) <= 1e-6)
})

zlow <- subset(pltobj$data, Bound == "Lower")$Z
expectedlowb <- x$lower$bound

assert("check Z values for lower boundary", {
  (abs(zlow[1] - expectedlowb[1]) <= 1e-6)
  (abs(zlow[2] - expectedlowb[2]) <= 1e-6)
  (abs(zlow[3] - expectedlowb[3]) <= 1e-6)
  (abs(zlow[4] - expectedlowb[4]) <= 1e-6)
  (abs(zlow[5] - expectedlowb[5]) <= 1e-6)
})

zup <- subset(pltobj$data, Bound == "Upper")$Z
expectedupb <- x$upper$bound
assert("check Z value for upper boundary", {
  (abs(zup[1] - expectedupb[1]) <= 1e-6)
  (abs(zup[2] - expectedupb[2]) <= 1e-6)
  (abs(zup[3] - expectedupb[3]) <= 1e-6)
  (abs(zup[4] - expectedupb[4]) <= 1e-6)
  (abs(zup[5] - expectedupb[5]) <= 1e-6)
})
