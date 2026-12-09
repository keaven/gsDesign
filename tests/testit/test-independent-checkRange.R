# Test checkRange function
#----------------------------------------------

assert("Test checkRange for invaild value for variable interval", {
  M <- c(3, 6, 2)
  (has_error(checkRange(M, 1:10)))
})


assert("Test checkRange valid value", {
  (!withVisible(checkRange(
    1:5,
    interval = c(1, 5),
    inclusion = c(TRUE, TRUE)
  ))$visible)
})
