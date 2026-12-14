assert("classed errors must escape the expression", {
  cls <- "gsDesign_test_condition"
  err <- errorCondition("bad input", class = cls)
  warn <- warningCondition("bad input", class = cls)
  (has_condition(stop(err), cls, "bad input"))
  (!has_condition(stop(err), cls, "different message"))
  (!has_condition(stop(err), "another_class"))
  (!suppressWarnings(has_condition(warning(warn), cls)))
  (!has_condition(tryCatch(stop(err), error = identity), cls))
})

assert("classed warnings let evaluation continue and preserve later errors", {
  cls <- "gsDesign_test_condition"
  warn <- warningCondition("deprecated input", class = cls)
  (has_condition(
    {
      warning(warn)
      value <- 42L
    },
    cls,
    type = "warning"
  ))
  (value %==% 42L)
  (has_error(
    has_condition(
      {
        warning(warn)
        stop("unexpected failure")
      },
      cls,
      type = "warning"
    ),
    "unexpected failure"
  ))
})

assert("classed warnings must be raised with the class and message", {
  cls <- "gsDesign_test_condition"
  warn <- warningCondition("deprecated input", class = cls)
  err <- errorCondition("deprecated input", class = cls)
  (has_condition(warning(warn), cls, "deprecated", type = "warning"))
  (!has_condition(NULL, cls, type = "warning"))
  (!suppressWarnings(has_condition(warning("other"), cls, type = "warning")))
  (!suppressWarnings(has_condition(
    warning(warn),
    cls,
    "different message",
    type = "warning"
  )))
  (has_error(has_condition(stop(err), cls, type = "warning"), "deprecated"))
})
