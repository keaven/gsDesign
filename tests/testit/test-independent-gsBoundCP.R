#---------------
##gsBoundCP
#--------------

# gsBoundCP: class(x) must be gsProbability or gsDesign.
assert("Test: gsBoundCP checking of class x", {
  x <- seq(1, 2, 0.5)
  (has_error(gsBoundCP(x, theta = 3.241516, r = 18)))
})

# checking for out of range for r.
assert("Test: out of range r", {
  x <- gsDesign(k = 3, test.type = 1, delta = 0.22)
  (has_error(gsBoundCP(x, theta = "thetahat", r = 71)))
})


assert("Test: invalide data type", {
  x <- gsDesign(k = 3, test.type = 2, n.fix = 800)
  (has_error(gsBoundCP(x, theta = 'a', r = 18)))
})


assert("Test: out of range theta", {
  x <- gsDesign(k = 3, test.type = 2, n.fix = 800)
  (has_error(gsBoundCP(x, theta = Inf, r = 18)))
})


assert("Test: output validation source: helper.R", {
  x <- gsDesign(k = 3, test.type = 1, delta = 0.22)
  BCP <- gsBoundCP(x, theta = 0.22, r = 18)
  expected_BCP <- validate_gsBoundCP(x)
  (all.equal(BCP, expected_BCP))
})
