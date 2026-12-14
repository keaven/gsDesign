# Regression tests for the numerical integration layer (gsbound, gsbound1,
# probrej, gsdensity, stdnorpts and their R wrappers).
#
# The fixture file pins the outputs of gsDesign 3.11.0 (Jennison & Turnbull
# grid, r = 18 unless stated) to 13 significant digits. Any change to the C
# integration code that is meant to be behavior-preserving must keep these
# tests passing; an intentional algorithm change must regenerate the fixtures
# (see the header of the fixture file) and document the differences.

fx <- local({
  source(file.path("fixtures", "numint-fixtures.R"), local = TRUE)
  numint_fixtures
})
tol <- 1e-10

assert("gsDesign() bounds, information and crossing probabilities are unchanged", {
  for (nm in names(fx$gsDesign)) {
    case <- fx$gsDesign[[nm]]
    x <- eval(parse(text = case$call))
    (all.equal(x$k, case$k))
    (all.equal(x$n.I, case$n.I, tolerance = tol))
    (all.equal(x$upper$bound, case$upper, tolerance = tol))
    (all.equal(unname(x$upper$prob), unname(case$upper_prob), tolerance = tol))
    (all.equal(x$en, case$en, tolerance = tol))
    (all.equal(x$theta, case$theta, tolerance = tol))
    if (!is.null(case$lower)) {
      (all.equal(x$lower$bound, case$lower, tolerance = tol))
      (all.equal(
        unname(x$lower$prob),
        unname(case$lower_prob),
        tolerance = tol
      ))
    }
    if (!is.null(case$harm)) {
      (all.equal(x$harm$bound, case$harm, tolerance = tol))
      (all.equal(unname(x$harm$prob), unname(case$harm_prob), tolerance = tol))
    }
    if (!is.null(case$falseposnb)) {
      (all.equal(x$falseposnb, case$falseposnb, tolerance = tol))
    }
  }
})

assert("gsProbability() crossing probabilities and expected information are unchanged", {
  for (nm in names(fx$gsProbability)) {
    case <- fx$gsProbability[[nm]]
    z <- do.call(gsProbability, case$args)
    (all.equal(unname(z$upper$prob), unname(case$upper), tolerance = tol))
    (all.equal(unname(z$lower$prob), unname(case$lower), tolerance = tol))
    (all.equal(z$en, case$en, tolerance = tol))
  }
})

assert("gsBound() and gsBound1() boundaries are unchanged", {
  for (nm in names(fx$gsBound)) {
    case <- fx$gsBound[[nm]]
    y <- eval(parse(text = case$call))
    (all.equal(y$a, case$a, tolerance = tol))
    (all.equal(y$b, case$b, tolerance = tol))
    (all.equal(y$error, case$error))
    if (!is.null(case$problo)) {
      (all.equal(y$problo, case$problo, tolerance = tol))
    }
  }
})

assert("gsDensity() sub-densities are unchanged", {
  xd <- gsDesign(k = 4, test.type = 4)
  d <- gsDensity(xd, theta = c(0, xd$delta), i = 2, zi = seq(-3, 4, 0.5))
  (all.equal(d$density, fx$gsDensity$i2$density, tolerance = tol))
  d <- gsDensity(
    xd,
    theta = c(0, xd$delta, 2 * xd$delta),
    i = 4,
    zi = c(-2, 0, 1.5, 2.5, 3.5),
    r = 10
  )
  (all.equal(d$density, fx$gsDensity$i4_r10$density, tolerance = tol))
  d <- gsDensity(xd, theta = 0.1, i = 1, zi = c(-1, 0, 1))
  (all.equal(d$density, fx$gsDensity$i1$density, tolerance = tol))
})

assert("normalGrid() points and weights are unchanged", {
  g <- normalGrid()
  (all.equal(g$z, fx$normalGrid$default$z, tolerance = tol))
  (all.equal(g$gridwgts, fx$normalGrid$default$gridwgts, tolerance = tol))
  (all.equal(sum(g$wgts), fx$normalGrid$default$wgts_sum, tolerance = tol))
  g <- normalGrid(r = 3, mu = 2, sigma = 3)
  (all.equal(g$z, fx$normalGrid$r3$z, tolerance = tol))
  (all.equal(g$gridwgts, fx$normalGrid$r3$gridwgts, tolerance = tol))
  g <- normalGrid(bounds = c(-1, 1))
  (all.equal(length(g$z), fx$normalGrid$bounds$n))
  (all.equal(sum(g$wgts), fx$normalGrid$bounds$wgts_sum, tolerance = tol))
})

assert("conditional and predictive power helpers built on the integration layer are unchanged", {
  xd <- gsDesign(k = 4, test.type = 4)
  y <- gsCP(xd, i = 2, zi = 1.2, theta = c(0, xd$delta))
  (all.equal(unname(y$upper$prob), unname(fx$gsCP$gsCP$upper), tolerance = tol))
  (all.equal(unname(y$lower$prob), unname(fx$gsCP$gsCP$lower), tolerance = tol))
  (all.equal(y$n.I, fx$gsCP$gsCP$n.I, tolerance = tol))
  (all.equal(gsPP(xd, i = 2, zi = 1.2), fx$gsCP$gsPP, tolerance = tol))
  (all.equal(gsPI(xd, i = 2, zi = 1.2, j = 3), fx$gsCP$gsPI, tolerance = 1e-6))
  (all.equal(
    gsPOS(xd, theta = c(0, xd$delta), wgts = c(.5, .5)),
    fx$gsCP$gsPOS,
    tolerance = tol
  ))
  (all.equal(
    gsCPOS(i = 2, xd, theta = c(0, xd$delta), wgts = c(.5, .5)),
    fx$gsCP$gsCPOS,
    tolerance = tol
  ))
  (all.equal(
    unname(as.matrix(gsBoundCP(xd))),
    unname(fx$gsCP$gsBoundCP),
    tolerance = tol
  ))
  (all.equal(
    gsBoundCP(gsDesign(k = 3, test.type = 1)),
    fx$gsCP$gsBoundCP1,
    tolerance = tol
  ))
  (all.equal(
    sequentialPValue(
      gsD = xd,
      n.I = c(100, 200, 300, 400),
      Z = c(1, 2, 2.5, 3),
      usTime = c(.25, .5, .75, 1)
    ),
    fx$sequentialPValue,
    tolerance = 1e-6
  ))
})
