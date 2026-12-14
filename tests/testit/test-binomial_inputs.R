assert("test.testBinomial.x2", {
  (has_error(testBinomial(x2 = "abc", x1 = 2, n1 = 2, n2 = 2)))
  (has_error(testBinomial(x2 = 3, x1 = 2, n1 = 2, n2 = 2)))
  (has_error(testBinomial(x2 = c(-1), x1 = 2, n1 = 2, n2 = 2)))
  (has_error(testBinomial(x2 = rep(2, 2), x1 = 2, n1 = rep(2, 3), n2 = 2)))
})

assert("test.testBinomial.x1", {
  (has_error(testBinomial(x1 = "abc", x2 = 2, n1 = 2, n2 = 2)))
  (has_error(testBinomial(x1 = 3, x2 = 2, n1 = 2, n2 = 2)))
  (has_error(testBinomial(x1 = c(-1), x2 = 2, n1 = 2, n2 = 2)))
  (has_error(testBinomial(x1 = rep(2, 2), x2 = 2, n1 = rep(2, 3), n2 = 2)))
})

assert("test.testBinomial.tol", {
  (has_error(testBinomial(
    tol = "abc",
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(testBinomial(
    tol = 0,
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
})

assert("test.testBinomial.scale", {
  (has_error(testBinomial(
    scale = 1,
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(testBinomial(
    scale = "abc",
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(testBinomial(
    scale = rep("RR", 2),
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
})

assert("test.testBinomial.n2", {
  (has_error(testBinomial(n2 = "abc", x1 = 2, x2 = 2, n1 = 2)))
  (has_error(testBinomial(n2 = 0, x1 = 2, x2 = 0, n1 = 2)))
})

assert("test.testBinomial.n1", {
  (has_error(testBinomial(n1 = "abc", x1 = 2, x2 = 2, n2 = 2)))
  (has_error(testBinomial(n1 = 0, x1 = 0, x2 = 2, n2 = 2)))
})

assert("test.testBinomial.delta0", {
  (has_error(testBinomial(
    delta0 = "abc",
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(testBinomial(
    delta0 = c(-1),
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(testBinomial(
    delta0 = 1,
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(testBinomial(
    delta0 = rep(0.1, 2),
    x1 = 2,
    x2 = 2,
    n1 = rep(2, 3),
    n2 = 2
  )))
})

assert("test.testBinomial.chisq", {
  (has_error(testBinomial(
    chisq = "abc",
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(testBinomial(
    chisq = c(-1),
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(testBinomial(
    chisq = 2,
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(testBinomial(
    chisq = rep(1, 2),
    x1 = 2,
    x2 = 2,
    n1 = rep(2, 3),
    n2 = 2
  )))
})

assert("test.testBinomial.adj", {
  (has_error(testBinomial(
    adj = "abc",
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(testBinomial(
    adj = c(-1),
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(testBinomial(
    adj = 2,
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(testBinomial(
    adj = rep(1, 2),
    x1 = 2,
    x2 = 2,
    n1 = rep(2, 3),
    n2 = 2
  )))
})
