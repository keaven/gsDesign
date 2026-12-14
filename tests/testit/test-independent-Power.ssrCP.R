#-------------------------------------------------------------------------------
# Power.ssrCP : output validation : computes unconditional power for a
# Sample size-re-estimation design.
# design derived by ssrCP.

# Expected Output Source is East 6.5
# Certain mismatches may be expected:
# around 2% in power and 5-10 in sample size
# Possible reasons:
# (i)  East Power computation is simulation based
# (ii) East Sample Size computation uses rounded sample sizes
#-------------------------------------------------------------------------------

assert("Test : checking r out of range : theta = NULL, delta = NULL", {
  xa <- ssrCP(
    z1 = seq(-3, 3, 0.1),
    theta = NULL,
    maxinc = 2,
    overrun = 0,
    beta = 0.1,
    cpadj = c(0.5, 1 - 0.2),
    x = gsDesign(k = 2, delta = 0.2),
    z2 = z2NC
  )

  (has_error(Power.ssrCP(x = xa, theta = NULL, delta = NULL, r = 81)))
})


assert("Test : checking r out of range : delta = NULL", {
  xa <- ssrCP(
    z1 = seq(-3, 3, 0.1),
    theta = NULL,
    maxinc = 2,
    overrun = 0,
    beta = 0.1,
    cpadj = c(0.5, 1 - 0.2),
    x = gsDesign(k = 2, delta = 0.2),
    z2 = z2NC
  )

  (has_error(Power.ssrCP(x = xa, theta = 0.5, delta = NULL, r = 81)))
})


assert("Test : checking r out of range : theta = NULL", {
  xa <- ssrCP(
    z1 = seq(-3, 3, 0.1),
    theta = NULL,
    maxinc = 2,
    overrun = 0,
    beta = 0.1,
    cpadj = c(0.5, 1 - 0.2),
    x = gsDesign(k = 2, delta = 0.2),
    z2 = z2NC
  )

  (has_error(Power.ssrCP(x = xa, theta = NULL, delta = 0.2, r = 81)))
})


assert("Test : checking x should be class of ssrCP", {
  xa <- gsDesign(
    k = 2,
    test.type = 2,
    n.fix = 800,
    timing = c(0.5, 1),
    delta1 = 0.1146049,
    delta0 = 0
  )

  (has_error(Power.ssrCP(x = xa, theta = NULL, delta = NULL, r = 18)))
})


# output validation : computes unconditional power for a conditional power.
assert("Test : output validation source : East 6.5 output", {
  xa <- gsDesign(
    k = 2,
    test.type = 2,
    n.fix = 3200,
    timing = c(0.9, 1),
    delta1 = 0.1146049,
    delta0 = 0
  )
  ssr <- ssrCP(
    z1 = 1.2,
    delta = 0.1146049,
    maxinc = 4,
    overrun = 0,
    beta = 0.1,
    cpadj = c(0.8, 0.9),
    x = xa,
    z2 = z2Z
  )
  res1 <- Power.ssrCP(x = ssr, theta = 0.057302441, r = 18)

  (all.equal(res1$Power, 0.90242, tolerance = 1e-1))
})


# output validation : computes unconditional power for a conditional power.
assert("Test : output validation source : East 6.5 output", {
  x <- gsDesign(
    k = 2,
    test.type = 2,
    n.fix = 3200,
    timing = c(0.5, 1),
    delta1 = 0.1146049,
    delta0 = 0
  )
  ssr <- ssrCP(
    z1 = 1.2,
    delta = 0.1146049,
    maxinc = 2,
    overrun = 0,
    beta = 0.2,
    cpadj = c(0.3, 0.8),
    x = x,
    z2 = z2Z
  )
  res2 <- Power.ssrCP(x = ssr, theta = 0.057302441, r = 18)

  (all.equal(res2$Power, 0.9214, tolerance = 1e-2))
})


# output validation : computes unconditional power for a conditional power.
assert("Test : output validation source : East 6.5", {
  x <- gsDesign(
    k = 2,
    test.type = 2,
    n.fix = 3200,
    timing = c(0.5, 1),
    delta1 = 0.1146049,
    delta0 = 0
  )
  ssr <- ssrCP(
    z1 = 1.2,
    delta = 0.1146049,
    maxinc = 2,
    overrun = 0,
    beta = 0.2,
    cpadj = c(0.5, 0.6),
    x = x,
    z2 = z2Z
  )
  res3 <- Power.ssrCP(x = ssr, theta = 0.057302441, r = 18)

  (all.equal(res3$Power, 0.901, tolerance = 1e-2))
})


assert("Test : no sample size re-estimation integrates over stage 1 bounds", {
  x <- gsDesign(
    k = 2,
    test.type = 2,
    n.fix = 3200,
    timing = c(0.5, 1),
    delta1 = 0.1146049,
    delta0 = 0
  )
  ssr <- ssrCP(
    z1 = 1.2,
    delta = 0.1146049,
    maxinc = 2,
    overrun = 0,
    beta = 0.2,
    cpadj = c(0.999, 0.9999),
    x = x,
    z2 = z2Z
  )

  res <- Power.ssrCP(x = ssr, theta = 0.057302441, r = 18)

  (all.equal(res$Power, 0.9, tolerance = 1e-7))
})


assert("Test : upper conditional power fallback uses underlying design bound", {
  x <- gsDesign(
    k = 2,
    test.type = 2,
    n.fix = 3200,
    timing = c(0.5, 1),
    delta1 = 0.1146049,
    delta0 = 0
  )
  ssr <- ssrCP(
    z1 = 1.2,
    delta = 0.1146049,
    maxinc = 2,
    overrun = 0,
    beta = 0.2,
    cpadj = c(0.99, 0.999),
    x = x,
    z2 = z2Z
  )

  res <- Power.ssrCP(x = ssr, theta = 0.057302441, r = 18)

  (is.data.frame(res))
  (is.finite(res$Power))
  (is.finite(res$en))
})
