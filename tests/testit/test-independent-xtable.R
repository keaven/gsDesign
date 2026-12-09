assert("xtable summaries align with gsDesign bounds", {
  design <- gsDesign(
    k = 2,
    alpha = 0.025,
    beta = 0.1,
    timing = 0.5,
    sfu = sfHSD,
    sfl = sfLDOF
  )

  (has_warning(
    xtab <- xtable(design, caption = "Test gsDesign Table", Nname = "N"),
    "Deprecated"
  ))

  (inherits(xtab, "xtable"))

  tab_df <- as.data.frame(xtab)
  bound_rows <- seq(1, by = 5, length.out = design$k)

  (all.equal(nrow(tab_df), design$k * 5))
  (colnames(tab_df) %==% c("Analysis", "Value", "Futility", "Efficacy"))

  (has_match(tab_df$Analysis[bound_rows[1]], I("IA 1")))
  (has_match(
    tab_df$Analysis[bound_rows[length(bound_rows)]],
    I("Final analysis")
  ))

  (all.equal(
    as.numeric(tab_df$Futility[bound_rows]),
    round(design$lower$bound, 2)
  ))
  (all.equal(
    as.numeric(tab_df$Efficacy[bound_rows]),
    round(design$upper$bound, 2)
  ))
})
