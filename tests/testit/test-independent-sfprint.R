assert("sfprint() fails for a spending function with a list parameter", {
  param <- list(trange = c(.2, .8), sf = sfHSD, param = 1)
  sf <- spendingFunction(alpha = .025, t = c(.1, .4), param)
  (has_error(capture.output(sfprint(sf))))
})
