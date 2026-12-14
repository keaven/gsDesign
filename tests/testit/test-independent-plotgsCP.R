#-------------------------------------------------------------------------------
# expected CP Calculations done using East 6.5
# source file : tests/benchmarks/gsqplot.cywx

# The tolerance in these tests is higher (1e-4) than what is used in other
# comparisons because the CP computations in the different softwares are
# expected to be slightly different.
#-------------------------------------------------------------------------------

assert("check plot data values, source: CP Calculations done using East 6.5", {
  x <- gsDesign(
    k = 3,
    test.type = 1,
    alpha = 0.025,
    beta = 0.1,
    delta1 = 0.3,
    sfu = sfLDOF
  )

  pltobj <- plotgsCP(x)
  plot_CP <- subset(pltobj$data, Bound == "Upper")$CP

  (abs(plot_CP[1] - 0.999999983702667) <= 1e-4)
  (abs(plot_CP[2] - 0.969550518393642) <= 1e-4)
})

assert("check plot data values for sample size,", {
  x <- gsDesign(
    k = 3,
    test.type = 1,
    alpha = 0.025,
    beta = 0.1,
    delta1 = 0.3,
    sfu = sfLDOF
  )
  pltobj <- plotgsCP(x)
  nplot <- subset(pltobj$data, Bound == "Upper")$N

  (abs(nplot[1] - x$n.I[1]) <= 1e-6)
  (abs(nplot[2] - x$n.I[2]) <= 1e-6)
})
