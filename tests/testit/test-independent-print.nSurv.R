#----------------------------------
### Testing  print.nSurv function
#----------------------------------

assert("Test: checking for incorrect input", {
  x <- 5
  (has_error(print.nSurv(x)))
})
