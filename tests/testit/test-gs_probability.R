assert("test.gsProbability.a", {
  (has_error(gsProbability(a = "abc")))
  (has_error(gsProbability(a = c(1, 2), k = 3)))
})

assert("test.gsProbability.b", {
  (has_error(gsProbability(b = "abc")))
  (has_error(gsProbability(b = c(1, 2), k = 3)))
})

assert("test.gsProbability.k", {
  (has_error(gsProbability(k = "abc")))
  (has_error(gsProbability(k = -1)))
  (has_error(gsProbability(k = 1, d = gsDesign())))
  (has_error(gsProbability(k = 31)))
  (has_error(gsProbability(k = seq(2))))
})

assert("test.gsProbability.n.I", {
  (has_error(gsProbability(n.I = "abc")))
  (has_error(gsProbability(n.I = 0)))
  (has_error(gsProbability(n.I = c(2, 1))))
  (has_error(gsProbability(n.I = c(1, 2), k = 3)))
})

assert("test.gsProbability.r", {
  (has_error(gsProbability(r = "abc")))
  (has_error(gsProbability(r = 0)))
  (has_error(gsProbability(r = 81)))
  (has_error(gsProbability(r = rep(1, 2))))
})

assert("test.gsProbability.theta", {
  (has_error(gsProbability(theta = "abc")))
})
