assert("gsUtilities checks validate inputs and ranges", {
  (is_silent(checkLengths(1:2, 3:4, 5:6)))
  (has_error(checkLengths(1, 2, 3, 4:5), "lengths of inputs are not all equal"))
  (is_silent(checkLengths(1, 2, 3, 4:5, allowSingle = TRUE)))

  (is_silent(checkRange(c(0.2, 0.8), interval = c(0, 1))))
  (has_error(checkRange(c(-0.1, 0.5), interval = c(0, 1)), "not on interval"))
  (has_error(
    checkRange(c(0.2, 0.3), interval = c(0, 1, 2)),
    "Interval input must contain two elements"
  ))
  (has_error(
    checkRange(0, interval = c(0, 1), inclusion = c(FALSE, TRUE)),
    "not on interval"
  ))

  (is_silent(checkScalar(3L, "integer")))
  (has_error(checkScalar(3.2, "integer"), "must be scalar of class"))
  (has_error(checkScalar(c(1, 2), "numeric"), "must be scalar of class"))
  (is_silent(checkScalar(0.5, "numeric", interval = c(0, 1))))

  (is_silent(checkVector(1:3, "numeric", length = 3)))
  (has_error(checkVector(matrix(1:4, 2, 2), "numeric"), "must be vector"))
  (has_error(checkVector(1:3, "numeric", length = 2), "varstr"))

  (is_silent(checkMatrix(matrix(1:4, 2, 2), "numeric", nrows = 2, ncols = 2)))
  (has_error(checkMatrix(list(1, 2), "numeric"), "must be matrix"))
})

assert("gsUtilities helper predicates behave as expected", {
  (isInteger(1))
  (isInteger(1:3))
  (!isInteger(1.2))
  (!isInteger("a"))

  tmp <- tempfile("gsdesign-md5-")
  dir.create(tmp)
  (is.na(checkMD5(dir = tmp)))
})

assert("checkMD5 compares files against MD5 entries", {
  tmp <- tempfile("gsdesign-md5-")
  dir.create(tmp)
  file_path <- file.path(tmp, "foo.txt")
  writeLines("abc", file_path)
  hash <- as.character(tools::md5sum(file_path))
  # checkMD5() prints the files that do not match
  check <- function(entry) {
    writeLines(entry, file.path(tmp, "MD5"))
    capture.output(ok <- checkMD5(dir = tmp))
    ok
  }
  (!check(paste(hash, file_path)))
  (!check(paste(hash, file.path(tmp, "missing.txt"))))
  (!check(paste("00000000000000000000000000000000", file_path)))
})
