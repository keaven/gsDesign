assert("Testing nNormal input types", {
  (has_error(nNormal(alpha = "abc")))
  (has_error(nNormal(beta = "abc")))
  (has_error(nNormal(delta1 = "abc")))
  (has_error(nNormal(sd = "abc")))
  (has_error(nNormal(sided = "abc")))
  (has_error(nNormal(delta0 = "abc")))
  (has_error(nNormal(outtype = "abc")))
})

assert("Testing nNormal input values", {
  x <- nNormal(outtype = 3)
  (all.equal(x$sd, x$sd2))
  (has_error(nNormal(delta1 = 1, delta0 = 1)))
})

assert("Testing nNormal output data frame", {
  x <- names(nNormal(outtype = 3))
  y <- c(
    "n",
    "n1",
    "n2",
    "alpha",
    "sided",
    "beta",
    "Power",
    "sd",
    "sd2",
    "delta1",
    "delta0",
    "se"
  )
  (all.equal(min(x == y), 1))
  x <- names(nNormal(outtype = 3, n = 200))
  (all.equal(min(x == y), 1))
  x <- names(nNormal(outtype = 2))
  y <- c("n1", "n2")
  (all.equal(min(x == y), 1))
  x <- names(nNormal(outtype = 2, n = 200))
  y <- c("n1", "n2", "Power")
  (all.equal(min(x == y), 1))
})

assert("Test nNormal numeric results", {
  # Use examples from vignette
  r <- 2
  sigma <- sqrt((1 + r) * (1.6^2 + 1.25^2 / r))
  theta <- 0.8 / sigma

  (all.equal(
    nNormal(
      delta1 = 0.8,
      sd = 1.6,
      sd2 = 1.25,
      alpha = 0.025,
      beta = .1,
      ratio = 2
    ),
    ((qnorm(.9) + qnorm(.975)) / theta)^2
  ))
  (all.equal(
    nNormal(
      delta1 = 0.8,
      sd = 1.6,
      sd2 = 1.25,
      alpha = 0.025,
      n = 200,
      ratio = 2
    ),
    pnorm(qnorm(.975) - sqrt(200) * theta, lower.tail = FALSE)
  ))
  # Check same power approximation vs simulation in nNormal vignette
  (all.equal(
    round(
      nNormal(
        delta1 = 0.8,
        sd = 1.6,
        sd2 = 1.25,
        alpha = 0.025,
        n = 200,
        ratio = 2
      ),
      2
    ),
    0.95
  ))
})
