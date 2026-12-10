#-----------------------------------
# Test binomialSPRT function
#-----------------------------------
## For comparing floating-point numbers, an exact match cannot be expected.
## For such test cases,the tolerance is set to 1e-6 (= 0.000001), a sufficiently
## low value.

validate_vd <- Validate_comp_sprt_bnd(
  alpha = 0.1,
  beta = 0.15,
  p0 = 0.05,
  p1 = 0.25,
  nmin = 10,
  nmax = 35
)

exct_des <- gsBinomialExact(
  k = nrow(validate_vd$bounds),
  theta <- c(0.05, 0.25),
  n.I = validate_vd$bounds$n,
  a = validate_vd$bounds$lbrnd,
  b = validate_vd$bounds$ubrnd
)


assert("Test binomialSPRT function source : independent R Program-helper.R", {
  binSPRT <- binomialSPRT(
    p0 = 0.05,
    p1 = 0.25,
    alpha = 0.1,
    beta = 0.15,
    minn = 10,
    maxn = 35
  )

  (all.equal(binSPRT$k, exct_des$k))

  (all(binSPRT$n.I == exct_des$n.I))

  (all(binSPRT$lower$bound == exct_des$lower$bound))

  (all(binSPRT$upper$bound == exct_des$upper$bound))

  ((abs(binSPRT$slope - validate_vd$slope)) <= 1e-6)

  # Test for y-intercept of lower boundary
  ((abs(binSPRT$intercept[1] - validate_vd$upint)) <= 1e-6)

  # Test for y-intercept of upper boundary
  ((abs(binSPRT$intercept[2] - validate_vd$lowint)) <= 1e-6)

  # Test for expected sample size under H0 : p0 = 0.05
  (abs(binSPRT$en[1] - exct_des$en[1]) <= 1e-6)

  # Test for expected sample size under H1 : p1 = 0.25
  (abs(binSPRT$en[2] - exct_des$en[2]) <= 1e-6)

  # Validate lower probability for analysis 15 under H0 : p0 = 0.05
  (abs(binSPRT$lower$prob[15, 1] - exct_des$lower$prob[15, 1]) <= 1e-6)

  # Validate lower probability for analysis 15 under H1 : p1 = 0.25
  (abs(binSPRT$lower$prob[15, 2] - exct_des$lower$prob[15, 2]) <= 1e-6)

  # Validate lower probability for analysis 23 under H0 : p0 = 0.05
  actual_output <- c(binSPRT$lower$prob[23, 1], binSPRT$lower$prob[23, 2])
  (abs(actual_output[1] - exct_des$lower$prob[23, 1]) <= 1e-6)

  # Validate lower probability for analysis 23 under H1 : p1 = 0.25
  (abs(actual_output[2] - exct_des$lower$prob[23, 2]) <= 1e-6)

  # Validate upper probability for analysis 15 under H0 : p0 = 0.05
  actual_output <- c(binSPRT$upper$prob[15, 1], binSPRT$upper$prob[15, 2])
  (abs(actual_output[1] - exct_des$upper$prob[15, 1]) <= 1e-6)

  # Validate upper probability for analysis 15 under H1 : p1 = 0.25
  (abs(actual_output[2] - exct_des$upper$prob[15, 2]) <= 1e-6)

  # Validate upper probability for analysis 23 under H0 : p0 = 0.05
  actual_output <- c(binSPRT$upper$prob[23, 1], binSPRT$upper$prob[23, 2])
  (abs(actual_output[1] - exct_des$upper$prob[23, 1]) <= 1e-6)

  # Validate upper probability for analysis 23 under H1 : p1 = 0.25
  (abs(actual_output[2] - exct_des$upper$prob[23, 2]) <= 1e-6)
})
