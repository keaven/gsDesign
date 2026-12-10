# -----------------------------------
# Test summary.spendfn function
#-----------------------------------

assert("Test: invalid object ", {
  x <- 5
  (has_error(summary.spendfn(x)))
})
