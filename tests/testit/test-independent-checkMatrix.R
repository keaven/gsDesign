# --------------------------------------------
# Test checkMatrix function
#----------------------------------------------

assert("Test checkMatrix with invalid input", {
  M <- 5
  (has_error(checkMatrix(M, nrows = 3, ncols = 3)))
})


assert("Test checkMatrix function for invalid nrows", {
  M <- matrix(
    c(32, 42, 54, 16, 7, 87, 49, 10, 11, 22, 24, 45),
    nrow = 4,
    byrow = TRUE
  )
  (has_error(checkRUEMatrix(M, nrows = 3, ncols = 3)))
})

assert("Test checkMatrix function for invalid ncols", {
  M <- matrix(
    c(32, 42, 54, 16, 7, 87, 49, 10, 11, 22, 24, 45),
    nrow = 4,
    byrow = TRUE
  )
  (has_error(checkMatrix(M, nrows = 4, ncols = 2)))
})


assert("Test checkMatrix function for invalid isType", {
  M <- matrix(
    c(32, 42, 54, 16, 7, 87, 49, 10, 11, 22, 24, 45),
    nrow = 4,
    byrow = TRUE
  )
  (has_error(checkMatrix(M, isType = "character")))
})

assert("Test checkMatrix function for invalid isType", {
  M <- matrix(c("a", "b", "cc", "aa", "cc", "dd"), nrow = 2, byrow = TRUE)
  (has_error(checkMatrix(M, isType = "numeric")))
})

assert("Test checkMatrix function for mixed data ", {
  M <- matrix(c(32, 42, 54, 16, 7, "a"), nrow = 2, byrow = TRUE)
  (has_error(checkMatrix(M, isType = "numeric")))
})

assert("Test checkMatrix function for data in valid interval", {
  M <- matrix(c(32, 42, 54, 16, 7, 34), nrow = 2, byrow = TRUE)
  (has_error(checkMatrix(M, interval = c(21, 45), isType = "numeric")))
})


assert("Test checkMatrix function for integer data", {
  M <- matrix(c(32L, 42.5, 54L, 16L), nrow = 2, byrow = TRUE)
  (has_error(checkMatrix(M, isType = "integer")))
})


assert("Test checkMatrix function for valid data", {
  M <- matrix(
    c(32, 42, 54, 16, 7, 87, 49, 10, 11, 22, 24, 45),
    nrow = 4,
    byrow = TRUE
  )
  (!withVisible(checkMatrix(M, nrows = 4, ncols = 3))$visible)
})
