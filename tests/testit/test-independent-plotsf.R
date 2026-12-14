#------------
## plotsf
#-----------
# spend Calculations done using East 6.5
# source file : tests/benchmark/gsqplot.cywx

# The tolerance in these tests is higher (1e-4) than what is used in other
# comparisons because the CP computations in the different softwares are
# expected to be slightly different.
#-------------------------------------------------------------------------------

assert('check plot data values, source: spend Calculations done using East 6.5', {
  x <- gsDesign(
    k = 3,
    test.type = 1,
    alpha = 0.025,
    beta = 0.1,
    delta1 = 0.3,
    sfu = sfLDOF
  )
  plotobj <- plotsf(x)

  res <- subset(plotobj$data, t == .5)
  (abs(res$spend - 0.00152532) <= 1e-4)
})

assert('check plot data values, source: spend Calculations done using East 6.5', {
  x <- gsDesign(
    k = 3,
    test.type = 1,
    alpha = 0.025,
    beta = 0.1,
    delta1 = 0.3,
    sfu = sfLDOF
  )
  plotobj <- plotsf(x)

  res <- subset(plotobj$data, t == .75)
  (abs(res$spend - 0.00965528) <= 1e-4)
})
