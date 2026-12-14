# Test toInteger
assert("Test: toInteger with invalid input", {
  M <- "a"

  (has_error(toInteger(x = M)))
})

assert("Test: toInteger for fractional and negative values", {
  x <- gsDesign(n.fix = 100)
  M <- 55.9

  (has_message(toInteger(x, ratio = M)))
  M <- -1
  (has_message(toInteger(x, ratio = M)))
  # Note that x$ratio = NULL
  (has_message(toInteger(x)))
})

assert("Test: toInteger for even sample size", {
  x <- gsDesign(n.fix = 100)

  (max(toInteger(x, ratio = 1)$n.I) %% 2 == 0)
})

assert("Test: toInteger for multiple of 5", {
  x <- gsDesign(n.fix = 100)

  (max(toInteger(x, ratio = 4)$n.I) %% 5 == 0)
})

# Now test survival endpoint
assert("Test: toInteger for survival endpoint event count works properly", {
  # This gives 252.1852 as sample size, 227.1393 as final event count
  x <- gsSurvCalendar(hr = 0.64)
  # Should derive interim integer events from timing and round up final event count.
  y <- toInteger(x)

  # Event counts converted to strictly increasing integers with rounded-up final count
  (all.equal(y$n.I[x$k], ceiling(x$n.I[x$k])))
  (all(diff(y$n.I) > 0))
  # Final sample size rounds to even
  (as.integer((y$eNC + y$eNE)[x$k]) %% 2 == 0)
  # Final sample size rounds up
  ((y$eNC + y$eNE - x$eNC - x$eNE)[x$k] >= 0)
})
