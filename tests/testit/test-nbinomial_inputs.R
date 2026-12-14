assert("test.nBinomial.alpha", {
  (has_error(nBinomial(alpha = "abc", p1 = 0.1, p2 = 0.2)))
  (has_error(nBinomial(alpha = 1, p1 = 0.1, p2 = 0.2, sided = 1)))
  (has_error(nBinomial(alpha = 0.5, p1 = 0.1, p2 = 0.2, sided = 2)))
  (has_error(nBinomial(alpha = 0, p1 = 0.1, p2 = 0.2, sided = 2)))
  (has_error(nBinomial(alpha = rep(0.1, 2), p1 = 0.1, p2 = 0.2)))
})

assert("test.nBinomial.beta", {
  (has_error(nBinomial(beta = "abc", p1 = 0.1, p2 = 0.2)))
  (has_error(nBinomial(beta = 0.7, p1 = 0.1, p2 = 0.2, sided = 1, alpha = 0.3)))
  (has_error(nBinomial(beta = 0, p1 = 0.1, p2 = 0.2)))
  (has_error(nBinomial(beta = rep(0.1, 2), p1 = 0.1, p2 = rep(0.2, 3))))
})

assert("test.nBinomial.delta0", {
  (has_error(nBinomial(delta0 = "abc", p1 = 0.1, p2 = 0.2)))
  (has_error(nBinomial(delta0 = 0, p1 = 0.1, p2 = 0.1)))
  (has_error(nBinomial(delta0 = 0.1, p1 = 0.2, p2 = 0.1)))
})

assert("test.nBinomial.outtype", {
  (has_error(nBinomial(outtype = "abc", p1 = 0.1, p2 = 0.2)))
  (has_error(nBinomial(outtype = 0, p1 = 0.1, p2 = 0.2)))
  (has_error(nBinomial(outtype = 4, p1 = 0.1, p2 = 0.2)))
  (has_error(nBinomial(outtype = rep(1, 2), p1 = 0.1, p2 = 0.2)))
})

assert("test.nBinomial.p1", {
  (has_error(nBinomial(p1 = "abc", p2 = 0.1)))
  (has_error(nBinomial(p1 = 0, p2 = 0.1)))
  (has_error(nBinomial(p1 = 1, p2 = 0.1)))
})

assert("test.nBinomial.p2", {
  (has_error(nBinomial(p2 = "abc", p1 = 0.1)))
  (has_error(nBinomial(p2 = 0, p1 = 0.1)))
  (has_error(nBinomial(p2 = 1, p1 = 0.1)))
})

assert("test.nBinomial.ratio", {
  (has_error(nBinomial(ratio = "abc", p1 = 0.1, p2 = 0.2)))
  (has_error(nBinomial(ratio = 0, p1 = 0.1, p2 = 0.2)))
  (has_error(nBinomial(ratio = rep(0.5, 2), p1 = 0.1, p2 = rep(0.2, 3))))
})

assert("test.nBinomial.scale", {
  (has_error(nBinomial(scale = 1, p1 = 0.1, p2 = 0.2)))
  (has_error(nBinomial(scale = "abc", p1 = 0.1, p2 = 0.2)))
  (has_error(nBinomial(scale = rep("RR", 2), p1 = 0.1, p2 = 0.2)))
})

assert("test.nBinomial.sided", {
  (has_error(nBinomial(sided = "abc", p1 = 0.1, p2 = 0.2)))
  (has_error(nBinomial(sided = 0, p1 = 0.1, p2 = 0.2)))
  (has_error(nBinomial(sided = 3, p1 = 0.1, p2 = 0.2)))
  (has_error(nBinomial(sided = rep(1, 2), p1 = 0.1, p2 = 0.2)))
})
