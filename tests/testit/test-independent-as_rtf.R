assert("optional no-futility rows retain their explanation in RTF and LaTeX", {
  design <- gsDesign(test.type = 8, delta1 = log(.65))
  summary <- gsBoundSummary(
    design,
    deltaname = "HR",
    logdelta = TRUE,
    exclude = c("B-value", "Spending", "CP", "CP H1", "PP")
  )
  path <- tempfile(fileext = ".rtf")
  as_rtf(summary, file = path)
  rtf <- paste(readLines(path, warn = FALSE), collapse = "\n")
  (has_match(rtf, I("No-futility rows")))
  (has_match(rtf, I("Actual cumulative stopping probability under the null")))
  (has_match(
    rtf,
    I("Actual cumulative stopping probability under the alternative")
  ))
  latex <- paste(
    capture.output(xprint(xtable::xtable(summary), comment = FALSE)),
    collapse = "\n"
  )
  (has_match(latex, I("No-futility rows")))
  (has_match(latex, I("must not be added")))
})

assert("gsBoundSummary() of a design sized with nSurvival() does not warn", {
  ss <- nSurvival(
    lambda1 = 0.2,
    lambda2 = 0.1,
    eta = 0.1,
    Ts = 2,
    Tr = 0.5,
    sided = 1,
    alpha = 0.025,
    ratio = 2
  )
  xs <- gsDesign(
    nFixSurv = ss$n,
    n.fix = ss$nEvents,
    delta1 = log(ss$lambda2 / ss$lambda1)
  )
  (!has_warning(gsBoundSummary(xs, logdelta = TRUE, ratio = ss$ratio)))
})
