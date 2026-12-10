assert("test.simBinomial.adj", {
  (has_error(simBinomial(
    adj = "abc",
    p1 = 0.1,
    p2 = 0.2,
    n1 = 1,
    n2 = 1
  )))
  (has_error(simBinomial(
    adj = c(-1),
    p1 = 0.1,
    p2 = 0.2,
    n1 = 1,
    n2 = 1
  )))
  (has_error(simBinomial(
    adj = 2,
    p1 = 0.1,
    p2 = 0.2,
    n1 = 1,
    n2 = 1
  )))
  (has_error(simBinomial(
    adj = rep(1, 2),
    p1 = 0.1,
    p2 = 0.2,
    n1 = rep(1, 3),
    n2 = 1
  )))
})

assert("test.simBinomial.chisq", {
  (has_error(simBinomial(
    chisq = "abc",
    p1 = 0.1,
    p2 = 0.2,
    n1 = 1,
    n2 = 1
  )))
  (has_error(simBinomial(
    chisq = c(-1),
    p1 = 0.1,
    p2 = 0.2,
    n1 = 1,
    n2 = 1
  )))
  (has_error(simBinomial(
    chisq = 2,
    p1 = 0.1,
    p2 = 0.2,
    n1 = 1,
    n2 = 1
  )))
  (has_error(simBinomial(
    chisq = rep(1, 2),
    p1 = 0.1,
    p2 = 0.2,
    n1 = 1,
    n2 = 1
  )))
})

assert("test.simBinomial.delta0", {
  (has_error(simBinomial(
    delta0 = "abc",
    p1 = 0.1,
    p2 = 0.2,
    n1 = 1,
    n2 = 1
  )))
  (has_error(simBinomial(
    delta0 = c(-1),
    p1 = 0.1,
    p2 = 0.2,
    n1 = 1,
    n2 = 1
  )))
  (has_error(simBinomial(
    delta0 = 1,
    p1 = 0.1,
    p2 = 0.2,
    n1 = 1,
    n2 = 1
  )))
  (has_error(simBinomial(
    delta0 = rep(0.1, 2),
    p1 = 0.1,
    p2 = 0.2,
    n1 = 1,
    n2 = 1
  )))
})

assert("test.simBinomial.n1", {
  (has_error(simBinomial(
    n1 = "abc",
    p1 = 0.1,
    p2 = 0.2,
    n2 = 2
  )))
  (has_error(simBinomial(n1 = 0, p1 = 0.1, p2 = 0.2, n2 = 2)))
  (has_error(simBinomial(
    n1 = rep(2, 2),
    p1 = 0.1,
    p2 = 0.2,
    n2 = 2
  )))
})

assert("test.simBinomial.n2", {
  (has_error(simBinomial(
    n2 = "abc",
    p1 = 0.1,
    p2 = 0.2,
    n1 = 2
  )))
  (has_error(simBinomial(n2 = 0, p1 = 0.1, p2 = 0.2, n1 = 2)))
  (has_error(simBinomial(
    n2 = rep(2, 2),
    p1 = 0.1,
    p2 = 0.2,
    n1 = 2
  )))
})

assert("test.simBinomial.p1", {
  (has_error(simBinomial(p1 = "abc", p2 = 0.1, n1 = 1, n2 = 1)))
  (has_error(simBinomial(p1 = 0, p2 = 0.1, n1 = 1, n2 = 1)))
  (has_error(simBinomial(p1 = 1, p2 = 0.1, n1 = 1, n2 = 1)))
  (has_error(simBinomial(
    p1 = rep(0.1, 2),
    p2 = 0.1,
    n1 = 1,
    n2 = 1
  )))
})

assert("test.simBinomial.p2", {
  (has_error(simBinomial(p2 = "abc", p1 = 0.1, n1 = 1, n2 = 1)))
  (has_error(simBinomial(p2 = 0, p1 = 0.1, n1 = 1, n2 = 1)))
  (has_error(simBinomial(p2 = 1, p1 = 0.1, n1 = 1, n2 = 1)))
  (has_error(simBinomial(
    p2 = rep(0.2, 2),
    p1 = 0.1,
    n1 = 1,
    n2 = 1
  )))
})

assert("test.simBinomial.scale", {
  (has_error(simBinomial(
    scale = 1,
    p1 = 0.1,
    p2 = 0.2,
    n1 = 1,
    n2 = 1
  )))
  (has_error(simBinomial(
    scale = "abc",
    p1 = 0.1,
    p2 = 0.2,
    n1 = 1,
    n2 = 1
  )))
  (has_error(simBinomial(
    scale = rep("RR", 2),
    p1 = 0.1,
    p2 = 0.2,
    n1 = 1,
    n2 = 1
  )))
})
