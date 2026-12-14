assert("survival methods belong in overall summaries only", {
  methods <- c(
    LachinFoulkes = "Lachin-Foulkes",
    Schoenfeld = "Schoenfeld",
    Freedman = "Freedman",
    BernsteinLagakos = "Bernstein-Lagakos"
  )
  for (method in names(methods)) {
    for (make in list(
      function() gsSurv(method = method),
      function() gsSurv(k = 1, test.type = 1, method = method),
      function() gsSurvCalendar(method = method)
    )) {
      x <- make()
      (has_match(
        summary(x),
        I(paste0("sample size/power method: ", methods[[method]]))
      ))
      out <- gsBoundSummary(x)
      (!any(grepl("Method:|method:", capture.output(print(out)))))
      old <- x
      old$method <- NULL
      (!grepl("method:", summary(old), fixed = TRUE))
      (all.equal(
        out[, -1],
        gsBoundSummary(old)[, -1],
        check.attributes = FALSE
      ))
    }
  }
  x <- gsDesign()
  text <- summary(x)
  x$method <- "Schoenfeld"
  (summary(x) %==% text)
})

summary_blocks <- function(x) {
  starts <- which(grepl("^(IA [0-9]+:|Final$)", x$Analysis))
  split(x, findInterval(seq_len(nrow(x)), starts))
}

assert("POS annotations are kept within each analysis regardless of exclusions", {
  x <- gsSurv()
  all <- gsBoundSummary(x, exclude = NULL)
  all_blocks <- summary_blocks(all)
  defaults <- c("B-value", "Spending", "CP", "CP H1", "PP")
  for (pos in c(FALSE, TRUE)) {
    for (excluded in list(
      NULL,
      defaults,
      c(defaults, "p (1-sided)"),
      unique(all$Value)
    )) {
      out <- gsBoundSummary(x, POS = pos, exclude = excluded)
      blocks <- summary_blocks(out)
      (length(blocks) == x$k)
      for (i in seq_len(x$k)) {
        b <- blocks[[i]]
        nnotes <- 4L + as.integer(pos && i == 1L) + as.integer(pos && i < x$k)
        original <- all_blocks[[i]]
        original <- original[!original$Value %in% excluded, , drop = FALSE]
        (all.equal(nrow(b), max(nnotes, nrow(original))))
        (has_match(b$Analysis[2], I("N:")))
        (has_match(b$Analysis[3], I("Events:")))
        (has_match(b$Analysis[4], I("Month:")))
        (all.equal(
          sum(grepl("Trial POS:", b$Analysis, fixed = TRUE)),
          as.integer(pos && i == 1L)
        ))
        (all.equal(
          sum(grepl("Post IA POS:", b$Analysis, fixed = TRUE)),
          as.integer(pos && i < x$k)
        ))
        (all.equal(
          lapply(b[b$Value != "", -1], identity),
          lapply(original[, -1], identity)
        ))
        (all(is.na(as.matrix(b[b$Value == "", -(1:2), drop = FALSE]))))
      }
      (!any(grepl("NA", capture.output(print(out)), fixed = TRUE)))
    }
  }
})

assert("alternate alpha columns align despite POS padding", {
  x <- gsSurv()
  out <- gsBoundSummary(x, POS = TRUE, alpha = c(.025, .01))
  ref <- gsBoundSummary(x, POS = FALSE, alpha = c(.025, .01))
  (all.equal(
    lapply(out[out$Value != "", -1], identity),
    lapply(ref[ref$Value != "", -1], identity)
  ))
  (all(is.na(out[out$Value == "", 3:ncol(out)])))
})

assert("fixed designs and rendered tables retain annotations", {
  for (x in list(gsSurv(), gsSurv(k = 1, test.type = 1))) {
    out <- gsBoundSummary(
      x,
      POS = TRUE,
      exclude = c(
        "Z",
        "B-value",
        "Spending",
        "CP",
        "CP H1",
        "PP",
        "p (1-sided)"
      )
    )
    (length(summary_blocks(out)) == x$k)
    html <- capture.output(print(
      xtable::xtable(out),
      type = "html",
      include.rownames = FALSE
    ))
    (any(grepl("Trial POS:", html, fixed = TRUE)))
    (!any(grepl("LachinFoulkes", html, fixed = TRUE)))
    if (requireNamespace("r2rtf", quietly = TRUE)) {
      path <- tempfile(fileext = ".rtf")
      (!has_error(as_rtf(out, file = path)))
      rtf <- readLines(path, warn = FALSE)
      (any(grepl("Trial POS:", rtf, fixed = TRUE)))
      (!any(grepl("LachinFoulkes", rtf, fixed = TRUE)))
    }
  }
})
