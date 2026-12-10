assert("Test : out of range x", {
  (has_error(varBinomial(
    x = -1,
    n = 100,
    delta0 = 0,
    ratio = 1,
    scale = "Difference"
  )))
})


assert("Test : out of range delta0", {
  (has_error(varBinomial(
    x = 50,
    n = 100,
    delta0 = 10,
    ratio = 1,
    scale = "Difference"
  )))
})


assert("Test : out of range delta0", {
  (has_error(varBinomial(
    x = 50,
    n = 100,
    delta0 = 0,
    ratio = -1,
    scale = "Difference"
  )))
})


assert("Test : out of range delta0", {
  (has_error(varBinomial(
    x = 50,
    n = 0,
    delta0 = 0,
    ratio = 1,
    scale = "Difference"
  )))
})


assert("Test : out of range delta0", {
  (has_error(varBinomial(
    x = 50,
    n = 100,
    delta0 = Inf,
    ratio = 1,
    scale = "rr"
  )))
})


assert("Test : output Validation scale = 'rr' source : independent R Program helper.R", {
  x <- 50
  n <- 100
  delta0 <- 0.5
  ratio <- 1
  scale <- "rr"

  res <- varBinomial(x, n, delta0, ratio, scale)
  expected_res <- validate_varBinom_rr(x, n, delta = delta0, ratio, scale)
  (all.equal(res, expected_res))
})


assert("Test : output Validation scale = 'RR' source : independent R Program helper.R", {
  x <- 36
  n <- 300
  delta0 <- 0.2
  ratio <- 2
  scale <- "RR"

  res <- varBinomial(x, n, delta0, ratio, scale)
  expected_res <- validate_varBinom_rr(x, n, delta = delta0, ratio, scale)
  (all.equal(res, expected_res))
})


assert("Test : output Validation scale = 'OR' source : independent R Program helper.R", {
  x <- 36
  n <- 300
  delta0 <- 0.2
  ratio <- 2
  scale <- "OR"

  res <- varBinomial(x, n, delta0, ratio, scale)
  expected_res <- validate_varBinom_or(x, n, delta = delta0, ratio)
  (all.equal(res, expected_res))
})


assert("Test : output Validation scale = 'RR' source : independent R Program helper.R", {
  x <- 36
  n <- 300
  delta0 <- 0
  ratio <- 2
  scale <- "RR"

  res <- varBinomial(x, n, delta0, ratio, scale)
  expected_res <- validate_varBinom_rr(x, n, delta = delta0, ratio)
  (all.equal(res, expected_res))
})


assert("Test : output Validation scale = 'OR' source : independent R Program helper.R", {
  x <- 36
  n <- 300
  delta0 <- 0
  ratio <- 2
  scale <- "OR"

  res <- varBinomial(x, n, delta0, ratio, scale)
  expected_res <- validate_varBinom_or(x, n, delta = delta0, ratio)
  (all.equal(res, expected_res))
})


assert("Test : output Validation scale = 'Difference' source : independent R Program helper.R", {
  x <- 50
  n <- 300
  delta0 <- 0
  ratio <- 3
  scale <- "Difference"

  res <- varBinomial(x, n, delta0, ratio, scale)
  expected_res <- validate_varBinom_Diff(x, n, delta = delta0, ratio)
  (all.equal(res, expected_res))
})

assert("Test : output Validation scale = 'Difference' with non-zero delta0", {
  for (ratio in c(1, 2)) {
    for (delta0 in c(0.1, -0.1)) {
      x <- 60
      n <- 300
      p <- x / n
      p1 <- p + ratio * delta0 / (ratio + 1)
      p2 <- p1 - delta0
      n1 <- n / (1 + ratio)
      n2 <- n - n1
      expected <- p1 * (1 - p1) / n1 + p2 * (1 - p2) / n2

      res <- varBinomial(
        x = x,
        n = n,
        delta0 = delta0,
        ratio = ratio,
        scale = "Difference"
      )
      (all.equal(res, expected, tolerance = 1e-10))
    }
  }
})
