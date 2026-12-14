# Test checkScalar function
#----------------------------------------------

assert("Test checkScalar for invalid value for isType", {
  x <- 5
  (has_error(checkScalar(x, isType = 12)))
})


assert("Test checkScalar with valid value", {
  x <- 5
  (!withVisible(checkScalar(x, isType = "numeric"))$visible)
})
