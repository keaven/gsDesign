assert("nBinomial1Sample returns full table when beta is NULL", {
  res <- nBinomial1Sample(
    p0 = 0.9,
    p1 = 0.95,
    alpha = 0.05,
    beta = NULL,
    n = 10:12
  )
  (is.data.frame(res))
  (all.equal(nrow(res), 3))
  (all(
    c("p0", "p1", "alpha", "beta", "n", "b", "alphaR", "Power") %in% names(res)
  ))
})

assert("nBinomial1Sample handles boundary conditions for power", {
  (has_error(
    nBinomial1Sample(p0 = 0.9, p1 = 0.95, alpha = 0.05, beta = 0.1, n = 5:6),
    "insufficient to power trial"
  ))
  (has_error(
    nBinomial1Sample(p0 = 0.5, p1 = 0.9, alpha = 0.05, beta = 0.9, n = 50:55),
    "All input sample sizes"
  ))
})

assert("nBinomial1Sample supports outtype and conservative options", {
  res <- nBinomial1Sample(
    p0 = 0.8,
    p1 = 0.9,
    alpha = 0.05,
    beta = 0.2,
    n = 70:90,
    outtype = 2,
    conservative = TRUE
  )
  (is.data.frame(res))
  (res$n %in% 70:90)

  n_required <- nBinomial1Sample(
    p0 = 0.8,
    p1 = 0.9,
    alpha = 0.05,
    beta = 0.2,
    n = 70:90,
    outtype = 1,
    conservative = FALSE
  )
  (n_required %in% 70:90)
})
