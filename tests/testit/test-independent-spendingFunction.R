#-----------------------------------
### Testing spendingFunction  function
#-----------------------------------

assert("Test: alpha - incorrect variable type", {
  tx <- (0:100) / 100
  param <- list(trange = c(.2, .8), sf = sfHSD, param = 1)

  (has_error(spendingFunction(alpha = "abc", t = c(.1, .4), param)))

  (has_error(spendingFunction(alpha = 0, t = c(.1, .4), param)))

  (has_error(spendingFunction(alpha = -1, t = c(.1, .4), param)))
})


# t is numeric vector
assert("Test: t - Checking Variable Type, Out-of-Range, Order-of-List", {
  param <- list(trange = c(.2, .8), sf = sfHSD, param = 1)

  (has_error(spendingFunction(alpha = .025, t = "a", param)))

  (has_error(spendingFunction(alpha = .025, t = c("a", "b"), param)))

  (has_error(spendingFunction(alpha = .025, t = c(-.5, .75), param)))

  (has_error(spendingFunction(alpha = .025, t = c(.5, -.75), param)))

  (has_error(spendingFunction(alpha = .025, t = c(1, -5), param)))
  (has_error(spendingFunction(alpha = .025, t = c(-1, 5), param)))
})


assert("Test: output validation for alpha - 0.025, Source: helper.R )", {
  tx <- c(.025, .05, .25, .75, 1)
  alpha <- 0.025
  param <- 1

  spend <- spendingFunction(alpha, tx, param)$spend
  expected_spend <- validate_spendingFunction(alpha, tx, param)
  (all.equal(spend, expected_spend))
})

assert("Test: output validation for alpha - 0.02, Source: helper.R )", {
  ## spendingFunction ###
  tx <- c(.2, .15, 1)
  alpha <- 0.02
  param <- NULL

  spend <- spendingFunction(alpha, tx, param)$spend
  expected_spend <- validate_spendingFunction(alpha, tx, param)
  (all.equal(spend, expected_spend))
})


assert("Test: output validation for param - 0, Source: helper.R )", {
  tx <- c(0.9, .5)
  alpha <- .01
  param <- 0

  spend <- spendingFunction(alpha, tx, param)$spend
  expected_spend <- validate_spendingFunction(alpha, tx, param)
  (all.equal(spend, expected_spend))
})


assert("Test: output validation for param - 5, Source: helper.R )", {
  tx <- c(.25, 0.5, 0.75, 1)
  alpha <- .025
  param <- 5

  spend <- spendingFunction(alpha, tx, param)$spend
  expected_spend <- validate_spendingFunction(alpha, tx, param)
  (all.equal(spend, expected_spend))
})
