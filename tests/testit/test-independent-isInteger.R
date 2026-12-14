# Test isInteger function
#----------------------------------------------

### Test isInteger
assert("Test: isInteger with invalid input", {
  M <- "a"
  (!isInteger(M))
})

assert("Test: isInteger for floating values", {
  M <- 55.9
  (!isInteger(M))
})

assert("Test: isInteger for floating value with decimal value 0", {
  M <- 55.00
  (isInteger(M))
})
