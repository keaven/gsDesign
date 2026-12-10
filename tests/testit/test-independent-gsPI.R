#---------------
## gsPI

# For this test case, the tolerance is set to 1e-4 (= 0.0001),
# the results should match up to 3-4 decimal places
#--------------

assert("Test: checking out of range i", {
  x <- gsDesign(k = 3, test.type = 1, n.fix = 800)
  (has_error(gsPI(
    x,
    i = 4,
    zi = 0,
    j = 2,
    level = 0.95,
    theta = c(0, 3),
    wgts = c(0.5, 0.5)
  )))
})


assert("Test: checking out of range zi", {
  x <- gsDesign(k = 3, test.type = 1, n.fix = 800)
  (has_error(gsPI(
    x,
    i = 1,
    zi = Inf,
    j = 2,
    level = 0.95,
    theta = c(0, 3),
    wgts = c(0.5, 0.5)
  )))
})


assert("Test: checking out of range zi", {
  x <- gsDesign(k = 3, test.type = 1, n.fix = 800)
  (has_error(gsPI(
    x,
    i = 1,
    zi = 1,
    j = 2,
    level = 0.95,
    theta = c(0, 3),
    wgts = c(-1, 1)
  )))
})


assert("Test: checking input length", {
  x <- gsDesign(k = 3, test.type = 1, n.fix = 800)
  (has_error(gsPI(
    x,
    i = 1,
    zi = 1,
    j = 2,
    level = 0.95,
    theta = c(0, 1.5, 3),
    wgts = c(0.5, 0.5)
  )))
})


assert("Test: checking out of range R", {
  x <- gsDesign(k = 3, test.type = 1, n.fix = 800)
  (has_error(gsPI(
    x,
    i = 1,
    zi = 1,
    j = 1,
    level = 0.95,
    theta = c(0, 3),
    wgts = c(0.5, 0.5)
  )))
})


assert("Test: checking variable type", {
  x <- seq(1, 2, 0.5)
  (has_error(gsPI(
    x,
    i = 1,
    zi = 1,
    j = 1,
    level = 0.95,
    theta = c(0, 3),
    wgts = c(0.5, 0.5)
  )))
})


assert("Test: checking output validation source: helper.R", {
  x <- gsDesign(
    k = 4,
    n.fix = 1371,
    timing = c(0.25, 0.5, 0.7),
    beta = 0.2,
    sfupar = -3,
    endpoint = "binomial",
    delta1 = 0.05
  )
  i <- 1
  j <- 3
  k <- x$k
  zi <- c(2.58, 1.93, 2.47, 2.41)
  alpha <- 0.1
  mu <- 0.05
  sigma1sq <- 0.025
  zi <- c(2.58, 1.93, 2.47, 2.41)
  prior <- normalGrid(mu = mu, sigma = sqrt(sigma1sq))

  PI <- gsPI(
    level = 0.9,
    x,
    i = i,
    j = 3,
    zi = zi[i],
    theta = prior$z,
    wgts = prior$wgts
  )

  expected_PI <- validate_gsPI(x, i, j, k, zi, alpha, mu, sigma1sq)

  (abs(PI[1] - expected_PI[1]) <= 1e-4)
  (all.equal(PI[2], expected_PI[2]))
})
