#----------------------------------
### Testing  print.eEvents function
#----------------------------------

assert("Test: checking function for incorrect input", {
  x <- 5
  (has_error(print.eEvents(x)))
})
