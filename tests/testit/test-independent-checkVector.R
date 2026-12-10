# Test checkVector function
#----------------------------------------------

assert("Test checkVector for invalid value for length", {
  x <- c(1, 5, 2, 3)
  (has_error(checkVector(x, length = "e")))
})


assert("Test checkVector length not matching vector length", {
  x <- c(1, 5, 2, 3)
  (has_error(checkVector(x, length = 2)))
})


assert("Test checkVector with correct value of the length parameter ", {
  x <- c(1, 5, 2, 3)
  (!withVisible(checkVector(x, length = 4))$visible)
})
