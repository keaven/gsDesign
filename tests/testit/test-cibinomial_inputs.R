assert("test.ciBinomial.adj", {
  (has_error(ciBinomial(
    adj = "abc",
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(ciBinomial(
    adj = c(-1),
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(ciBinomial(
    adj = 2,
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(ciBinomial(
    adj = rep(1, 2),
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
})

assert("test.ciBinomial.alpha", {
  (has_error(ciBinomial(
    alpha = "abc",
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(ciBinomial(
    alpha = 1,
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(ciBinomial(
    alpha = 0,
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(ciBinomial(
    alpha = rep(0.1, 2),
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
})

assert("test.ciBinomial.n1", {
  (has_error(ciBinomial(n1 = "abc", x1 = 2, x2 = 2, n2 = 2)))
  (has_error(ciBinomial(n1 = 0, x1 = 0, x2 = 2, n2 = 2)))
  (has_error(ciBinomial(n1 = rep(2, 2), x1 = 2, x2 = 2, n2 = 2)))
})

assert("test.ciBinomial.n2", {
  (has_error(ciBinomial(n2 = "abc", x1 = 2, x2 = 2, n1 = 2)))
  (has_error(ciBinomial(n2 = 0, x1 = 2, x2 = 0, n1 = 2)))
  (has_error(ciBinomial(n2 = rep(2, 2), x1 = 2, x2 = 2, n1 = 2)))
})

assert("test.ciBinomial.scale", {
  (has_error(ciBinomial(
    scale = 1,
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(ciBinomial(
    scale = "abc",
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(ciBinomial(
    scale = rep("Difference", 2),
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
})

assert("test.ciBinomial.tol", {
  (has_error(ciBinomial(
    tol = "abc",
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
  (has_error(ciBinomial(
    tol = 0,
    x1 = 2,
    x2 = 2,
    n1 = 2,
    n2 = 2
  )))
})

assert("test.ciBinomial.x1", {
  (has_error(ciBinomial(x1 = "abc", x2 = 2, n1 = 2, n2 = 2)))
  (has_error(ciBinomial(x1 = 3, x2 = 2, n1 = 2, n2 = 2)))
  (has_error(ciBinomial(x1 = c(-1), x2 = 2, n1 = 2, n2 = 2)))
  (has_error(ciBinomial(x1 = rep(2, 2), x2 = 2, n1 = 2, n2 = 2)))
})

assert("test.ciBinomial.x2", {
  (has_error(ciBinomial(x2 = "abc", x1 = 2, n1 = 2, n2 = 2)))
  (has_error(ciBinomial(x2 = 3, x1 = 2, n1 = 2, n2 = 2)))
  (has_error(ciBinomial(x2 = c(-1), x1 = 2, n1 = 2, n2 = 2)))
  (has_error(ciBinomial(x2 = rep(2, 2), x1 = 2, n1 = 2, n2 = 2)))
})
