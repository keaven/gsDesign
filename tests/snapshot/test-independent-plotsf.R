assert("plotsf() renders spending functions with base graphics and ggplot2", {
  design <- function(test.type) {
    gsDesign(
      k = 3,
      test.type = test.type,
      alpha = 0.025,
      beta = 0.1,
      delta1 = 0.3,
      sfu = sfLDOF
    )
  }
  (svg_snapshot("plotsf/test-type-1", plotsf(x = design(1))))
  (svg_snapshot("plotsf/test-type-4", plotsf(x = design(4), base = FALSE)))
  (svg_snapshot("plotsf/test-type-5", plotsf(x = design(5), base = TRUE)))
})
