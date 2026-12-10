### Utility functions for gsDesign stress tests

"alpha.beta.range.util" <- function(alpha, beta, type, sf) {
  no.err <- TRUE

  for (a in alpha) {
    for (b in beta) {
      # sfLDPocock, test.type=3: errors with alpha >= .5 and beta close to 1 - alpha
      if (b < 1 - a - 0.1) {
        # cat("a = ", a, "b = ", b, "\n")
        res <- try(gsDesign(test.type = type, alpha = a, beta = b, sfu = sf))

        if (inherits(res, "try-error")) {
          no.err <- FALSE
        }
      }
    }
  }

  no.err
}

"param.range.util" <- function(param, type, sf) {
  no.err <- TRUE

  for (p in param) {
    res <- try(gsDesign(test.type = type, sfu = sf, sfupar = p))

    if (inherits(res, "try-error")) {
      no.err <- FALSE
    }
  }

  no.err
}


if (run_full_stress_tests) {
  a1 <- round(seq(from = 0.05, to = 0.95, by = 0.05), 2)
  a2 <- round(seq(from = 0.05, to = 0.45, by = 0.05), 2)
  b <- round(seq(from = 0.05, to = 0.95, by = 0.05), 2)
  nu <- round(seq(from = 0.1, to = 1.5, by = 0.1), 1)
  rho <- round(seq(from = 1, to = 15, by = 1), 0)
  gamma <- round(seq(from = -5, to = 5, by = 1), 0)
} else {
  a1 <- c(0.05, 0.5, 0.95)
  a2 <- c(0.05, 0.25, 0.45)
  b <- c(0.05, 0.5, 0.85)
  nu <- c(0.1, 0.8, 1.5)
  rho <- c(1, 8, 15)
  gamma <- c(-5, 0, 5)
}


assert("test.stress.sfExp.type1", {
  no.errors <- param.range.util(param = nu, type = 1, sf = sfExponential)
  (no.errors)
})

assert("test.stress.sfExp.type2", {
  no.errors <- param.range.util(param = nu, type = 2, sf = sfExponential)
  (no.errors)
})

assert("test.stress.sfExp.type3", {
  no.errors <- param.range.util(param = nu, type = 3, sf = sfExponential)
  (no.errors)
})

assert("test.stress.sfExp.type4", {
  no.errors <- param.range.util(param = nu, type = 4, sf = sfExponential)
  (no.errors)
})

assert("test.stress.sfExp.type5", {
  no.errors <- param.range.util(param = nu, type = 5, sf = sfExponential)
  (no.errors)
})

assert("test.stress.sfExp.type6", {
  no.errors <- param.range.util(param = nu, type = 6, sf = sfExponential)
  (no.errors)
})

assert("test.stress.sfHSD.type1", {
  no.errors <- param.range.util(param = gamma, type = 1, sf = sfHSD)
  (no.errors)
})

assert("test.stress.sfHSD.type2", {
  no.errors <- param.range.util(param = gamma, type = 2, sf = sfHSD)
  (no.errors)
})

assert("test.stress.sfHSD.type3", {
  no.errors <- param.range.util(param = gamma, type = 3, sf = sfHSD)
  (no.errors)
})

assert("test.stress.sfHSD.type4", {
  no.errors <- param.range.util(param = gamma, type = 4, sf = sfHSD)
  (no.errors)
})

assert("test.stress.sfHSD.type5", {
  no.errors <- param.range.util(param = gamma, type = 5, sf = sfHSD)
  (no.errors)
})

assert("test.stress.sfHSD.type6", {
  no.errors <- param.range.util(param = gamma, type = 6, sf = sfHSD)
  (no.errors)
})

assert("test.stress.sfLDOF.type1", {
  no.errors <- alpha.beta.range.util(
    alpha = a1,
    beta = b,
    type = 1,
    sf = sfLDOF
  )
  (no.errors)
})

assert("test.stress.sfLDOF.type2", {
  no.errors <- alpha.beta.range.util(
    alpha = a2,
    beta = b,
    type = 2,
    sf = sfLDOF
  )
  (no.errors)
})

assert("test.stress.sfLDOF.type3", {
  no.errors <- alpha.beta.range.util(
    alpha = a1,
    beta = b,
    type = 3,
    sf = sfLDOF
  )
  (no.errors)
})

assert("test.stress.sfLDOF.type4", {
  no.errors <- alpha.beta.range.util(
    alpha = a1,
    beta = b,
    type = 4,
    sf = sfLDOF
  )
  (no.errors)
})

assert("test.stress.sfLDOF.type5", {
  no.errors <- alpha.beta.range.util(
    alpha = a1,
    beta = b,
    type = 5,
    sf = sfLDOF
  )
  (no.errors)
})

assert("test.stress.sfLDOF.type6", {
  no.errors <- alpha.beta.range.util(
    alpha = a1,
    beta = b,
    type = 6,
    sf = sfLDOF
  )
  (no.errors)
})

assert("test.stress.sfLDPocock.type1", {
  no.errors <- alpha.beta.range.util(
    alpha = a1,
    beta = b,
    type = 1,
    sf = sfLDPocock
  )
  (no.errors)
})

assert("test.stress.sfLDPocock.type2", {
  no.errors <- alpha.beta.range.util(
    alpha = a2,
    beta = b,
    type = 2,
    sf = sfLDPocock
  )
  (no.errors)
})

assert("test.stress.sfLDPocock.type3", {
  no.errors <- alpha.beta.range.util(
    alpha = a1,
    beta = b,
    type = 3,
    sf = sfLDPocock
  )
  (no.errors)
})

assert("test.stress.sfLDPocock.type4", {
  no.errors <- alpha.beta.range.util(
    alpha = a1,
    beta = b,
    type = 4,
    sf = sfLDPocock
  )
  (no.errors)
})

assert("test.stress.sfLDPocock.type5", {
  no.errors <- alpha.beta.range.util(
    alpha = a1,
    beta = b,
    type = 5,
    sf = sfLDPocock
  )
  (no.errors)
})

assert("test.stress.sfLDPocock.type6", {
  no.errors <- alpha.beta.range.util(
    alpha = a1,
    beta = b,
    type = 6,
    sf = sfLDPocock
  )
  (no.errors)
})

assert("test.stress.sfPower.type1", {
  no.errors <- param.range.util(param = rho, type = 1, sf = sfPower)
  (no.errors)
})

assert("test.stress.sfPower.type2", {
  no.errors <- param.range.util(param = rho, type = 2, sf = sfPower)
  (no.errors)
})

assert("test.stress.sfPower.type3", {
  no.errors <- param.range.util(param = rho, type = 3, sf = sfPower)
  (no.errors)
})

assert("test.stress.sfPower.type4", {
  no.errors <- param.range.util(param = rho, type = 4, sf = sfPower)
  (no.errors)
})

assert("test.stress.sfPower.type5", {
  no.errors <- param.range.util(param = rho, type = 5, sf = sfPower)
  (no.errors)
})

assert("test.stress.sfPower.type6", {
  no.errors <- param.range.util(param = rho, type = 6, sf = sfPower)
  (no.errors)
})
