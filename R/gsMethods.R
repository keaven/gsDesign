# print.gsProbability roxy [sinew] ----
#' @export
#' @rdname gsProbability
#' @importFrom stats pnorm
# print.gsProbability function [sinew] ----
print.gsProbability <- function(x, ...) {
  ntxt <- "N "
  nval <- ceiling(x$n.I)
  nspace <- log10(x$n.I[x$k])
  for (i in 1:nspace)
  {
    cat(" ")
  }

  cat("            ")
  if (min(x$lower$bound) < 0) {
    cat(" ")
  }
  if (max(class(x) == "gsBinomialExact") == 1) {
    cat("Bounds")
    y <- cbind(1:x$k, nval, x$lower$bound, round(x$upper$bound, 2))
    colnames(y) <- c("Analysis", "  N", "  a", "  b")
  } else {
    cat("Lower bounds   Upper bounds")
    y <- cbind(
      1:x$k, nval, round(x$lower$bound, 2), round(stats::pnorm(x$lower$bound), 4),
      round(x$upper$bound, 2), round(stats::pnorm(-x$upper$bound), 4)
    )
    colnames(y) <- c("Analysis", ntxt, "Z  ", "Nominal p", "Z  ", "Nominal p")
  }
  rownames(y) <- rep(" ", x$k)
  cat("\n")
  print(y)
  cat("\nBoundary crossing probabilities and expected sample size assume\n")
  cat("any cross stops the trial\n\n")
  j <- length(x$theta)
  sump <- 1:j
  for (m in 1:j)
  {
    sump[m] <- sum(x$upper$prob[, m])
  }
  y <- round(cbind(x$theta, t(x$upper$prob), sump, x$en), 4)
  y[, x$k + 3] <- round(y[, x$k + 3], 1)
  rownames(y) <- rep(" ", j)
  colnames(y) <- c("Theta", 1:x$k, "Total", "E{N}")
  cat("Upper boundary\n")
  cat("          Analysis\n")
  print(y)

  for (m in 1:j)
  {
    sump[m] <- sum(x$lower$prob[, m])
  }

  y <- round(cbind(x$theta, t(x$lower$prob), sump), 4)
  rownames(y) <- rep(" ", j)
  colnames(y) <- c("Theta", 1:x$k, "Total")
  cat("\nLower boundary\n")
  cat("          Analysis\n")
  print(y)
  invisible(x)
}


# summary.gsDesign roxy [sinew] ----
#' @export
#' @rdname gsBoundSummary
# summary.gsDesign function [sinew] ----
summary.gsDesign <- function(object, information = FALSE, timeunit = "months", ...) {
  out <- NULL
  if (object$test.type == 1) {
    out <- paste(
      out,
      if (object$k == 1) "One-sided fixed design with " else "One-sided group sequential design with ",
      sep = ""
    )
  } else if (object$test.type == 2) {
    out <- paste(out, "Symmetric two-sided group sequential design with ", sep = "")
  } else if (object$test.type %in% c(7, 8)) {
    out <- paste(out, "Asymmetric two-sided group sequential design with ", sep = "")
    if (object$test.type == 7) {
      out <- paste(out, "binding futility and harm bounds, ", sep = "")
    } else {
      out <- paste(out, "non-binding futility and harm bounds, ", sep = "")
    }
  } else {
    out <- paste(out, "Asymmetric two-sided group sequential design with ", sep = "")
    if (object$test.type %in% c(2, 3, 5)) {
      out <- paste(out, "binding futility bound, ", sep = "")
    } else {
      out <- paste(out, "non-binding futility bound, ", sep = "")
    }
  }
  out <- paste(
    out,
    object$k,
    if (object$k == 1) " analysis, " else " analyses, ",
    sep = ""
  )
  if (object$nFixSurv > 0) {
    out <- paste(out, "time-to-event outcome with sample size ", ceiling(object$nSurv),
      " and ", ceiling(object$n.I[object$k]), " events required, ",
      sep = ""
    )
  } else if ("gsSurv" %in% class(object)) {
    experimental_n <- gsRoundNearInteger(rowSums(object$eNE))
    control_n <- gsRoundNearInteger(rowSums(object$eNC))
    out <- paste(out, "time-to-event outcome with sample size ",
      ifelse(object$ratio == 1, 2 * ceiling(experimental_n)[object$k],
        (ceiling(experimental_n) + ceiling(control_n))[object$k]
      ),
      " and ", ceiling(gsRoundNearInteger(object$n.I[object$k])),
      " events required, ",
      sep = ""
    )
  } else if (information) {
    out <- paste(out, " total information ", round(object$n.I[object$k], 2), ", ", sep = "")
  } else {
    out <- paste(out, "sample size ", ceiling(object$n.I[object$k]), ", ", sep = "")
  }
  out <- paste(out, 100 * (1 - object$beta), " percent power, ", 100 * object$alpha, " percent (1-sided) Type I error", sep = "")
  if ("gsSurv" %in% class(object)) {
    if (is.character(object$method) && length(object$method) == 1L &&
        !is.na(object$method) && nzchar(object$method)) {
      method_name <- switch(object$method,
        LachinFoulkes = "Lachin-Foulkes", BernsteinLagakos = "Bernstein-Lagakos",
        object$method
      )
      out <- paste0(out, " (sample size/power method: ", method_name, ")")
    }
    out <- paste(out, " to detect a hazard ratio of ", round(object$hr, 2), sep = "")
    if (object$hr0 != 1) out <- paste(out, " with a null hypothesis hazard ratio of ", round(object$hr0, 2), sep = "")
    out <- paste(out, ". Enrollment and total study durations are assumed to be ", round(sum(object$R), 1),
      " and ", round(max(object$T), 1), " ", timeunit, ", respectively",
      sep = ""
    )
  }
  if ("gsSurv" %in% class(object) && object$k == 1) {
    out <- paste0(out, ".")
  } else {
    if (object$test.type == 2) {
      out <- paste(out, ". Bounds derived using a ", sep = "")
    } else {
      out <- paste(out, ". Efficacy bounds derived using a", sep = "")
    }
    out <- paste(out, " ", summary(object$upper), ".", sep = "")
    if (object$test.type > 2) out <- paste(out, " Futility bounds derived using a ", summary(object$lower), ".", sep = "")
    if (object$test.type %in% c(7, 8)) out <- paste(out, " Harm bounds derived using a ", summary(object$harm), ".", sep = "")
  }
  return(out)
}

# gsBoundDisplayInactive: identify analyses that should display NA
gsBoundDisplayInactive <- function(bound_obj, test_flag = NULL, spend_tol = 1e-12) {
  if (is.null(bound_obj) || is.null(bound_obj$bound)) {
    return(logical(0))
  }

  inactive <- rep(FALSE, length(bound_obj$bound))
  if (!is.null(test_flag)) {
    inactive <- inactive | !test_flag
  }
  if (!is.null(bound_obj$spend)) {
    inactive <- inactive | abs(bound_obj$spend) <= spend_tol
  }
  inactive
}

# gsApplyNAMask: replace inactive bound columns with NA in print.gsDesign matrix
gsApplyNAMask <- function(y, x) {
  # For test.type 7/8: columns are Analysis, N, Harm(Z,p,Spend), Futility(Z,p,Spend), Upper(Z,p,Spend)
  # For test.type 3-6: columns are Analysis, N, Lower(Z,p,Spend), Upper(Z,p,Spend)
  # For test.type 1: columns are Analysis, N, Upper(Z,p,Spend)
  nc <- ncol(y)
  upper_inactive <- gsBoundDisplayInactive(x$upper, x$testUpper)
  if (length(upper_inactive) > 0 && any(upper_inactive)) {
    upper_cols <- (nc - 2):nc
    y[upper_inactive, upper_cols] <- NA
  }
  lower_inactive <- gsBoundDisplayInactive(x$lower, x$testLower)
  if (x$test.type %in% c(7, 8) && length(lower_inactive) > 0 && any(lower_inactive)) {
    # Futility cols are after harm (3 cols) and after Analysis+N (2 cols) = cols 6:8
    fut_cols <- 6:8
    y[lower_inactive, fut_cols] <- NA
  } else if (x$test.type > 2 && length(lower_inactive) > 0 && any(lower_inactive)) {
    lower_cols <- 3:5
    y[lower_inactive, lower_cols] <- NA
  }
  harm_inactive <- gsBoundDisplayInactive(x$harm, x$testHarm)
  if (x$test.type %in% c(7, 8) && length(harm_inactive) > 0 && any(harm_inactive)) {
    harm_cols <- 3:5
    y[harm_inactive, harm_cols] <- NA
  }
  y
}

# print.gsDesign roxy [sinew] ----
#' @export
#' @rdname gsBoundSummary
# print.gsDesign function [sinew] ----
print.gsDesign <- function(x, ...) {
  if (x$nFixSurv > 0) {
    cat("Group sequential design sample size for time-to-event outcome\n",
      "with sample size ", x$nSurv, ". The analysis plan below shows events\n",
      "at each analysis.\n",
      sep = ""
    )
  }

  if (x$test.type == 1) {
    cat("One-sided")
  } else if (x$test.type == 2) {
    cat("Symmetric two-sided")
  } else {
    cat("Asymmetric two-sided")
  }

  cat(" group sequential design with\n")
  cat(100 * (1 - x$beta), "% power and", 100 * x$alpha, "% Type I Error.\n")
  if (x$test.type > 1) {
    if (x$test.type %in% c(4, 6, 8)) {
      cat("Upper bound spending computations assume\ntrial continues if lower bound is crossed.\n\n")
    } else if (x$test.type == 7) {
      cat("Upper bound spending computations assume trial stops\nif a bound is crossed.\n\n")
    } else {
      cat("Spending computations assume trial stops\nif a bound is crossed.\n\n")
    }
  }
  if (x$n.fix != 1) {
    ntxt <- "N "
    nval <- ceiling(x$n.I)
    nspace <- log10(x$n.I[x$k])
    for (i in 1:nspace)
    {
      cat(" ")
    }
    cat("            ")
  } else {
    ntxt <- "Ratio*"
    nval <- round(x$n.I, 3)
    cat("           Sample\n")
    cat("            Size ")
  }
  if (x$test.type %in% c(7, 8)) {
    cat("  ----Harm bounds----  ----Futility bounds----  ----Upper bounds-----")
    y <- cbind(
      1:x$k, nval,
      round(x$harm$bound, 2), round(stats::pnorm(x$harm$bound), 4), round(x$harm$spend, 4),
      round(x$lower$bound, 2), round(stats::pnorm(x$lower$bound), 4), round(x$lower$spend, 4),
      round(x$upper$bound, 2), round(stats::pnorm(-x$upper$bound), 4), round(x$upper$spend, 4)
    )
    colnames(y) <- c("Analysis", ntxt, "Z  ", "Nominal p", "Spend#", "Z  ", "Nominal p", "Spend+", "Z  ", "Nominal p", "Spend++")
  } else if (x$test.type > 2) {
    if (min(x$lower$bound) < 0) {
      cat(" ")
    }
    cat("  ----Lower bounds----  ----Upper bounds-----")
    y <- cbind(
      1:x$k, nval, round(x$lower$bound, 2), round(stats::pnorm(x$lower$bound), 4),
      round(x$lower$spend, 4), round(x$upper$bound, 2), round(stats::pnorm(-x$upper$bound), 4),
      round(x$upper$spend, 4)
    )
    colnames(y) <- c("Analysis", ntxt, "Z  ", "Nominal p", "Spend+", "Z  ", "Nominal p", "Spend++")
  } else {
    y <- cbind(
      1:x$k, nval, round(x$upper$bound, 2), round(stats::pnorm(-x$upper$bound), 4),
      round(x$upper$spend, 4)
    )
    colnames(y) <- c("Analysis", ntxt, "Z  ", "Nominal p", "Spend")
  }
  rownames(y) <- rep(" ", x$k)
  cat("\n")
  # Mask inactive bounds as NA in the display matrix
  y <- gsApplyNAMask(y, x)
  print(y)
  cat("     Total")
  if (x$n.fix != 1) {
    for (i in 1:nspace)
    {
      cat(" ")
    }
  } else {
    cat("     ")
  }
  cat("                  ")

  if (x$test.type %in% c(7, 8)) {
    cat(format(round(sum(x$harm$spend), 4), nsmall = 4), "                ")
    cat(format(round(sum(x$lower$spend), 4), nsmall = 4), "                ")
  } else if (x$test.type > 2) {
    if (min(x$lower$bound) < 0) {
      cat(" ")
    }
    cat(format(round(sum(x$lower$spend), 4), nsmall = 4), "                ")
  }

  cat(format(round(sum(x$upper$spend), 4), nsmall = 4), "\n")

  if (x$test.type %in% c(7, 8)) {
    cat("# harm bound spending (under H0, ignoring futility stopping):\n ")
    cat(summary(x$harm), ".\n", sep = "")
    cat("+ futility bound beta spending (under H1):\n ")
    cat(summary(x$lower), ".\n", sep = "")
  } else if (x$test.type > 4) {
    cat("+ lower bound spending (under H0):\n ")
    cat(summary(x$lower), ".", sep = "")
  } else if (x$test.type > 2) {
    cat("+ lower bound beta spending (under H1):\n ")
    cat(summary(x$lower), ".", sep = "")
  }

  cat("\n++ alpha spending:\n ")
  cat(summary(x$upper), ".\n", sep = "")

  if (x$n.fix == 1) {
    cat("* Sample size ratio compared to fixed design with no interim\n")
  }

  cat("\nBoundary crossing probabilities and expected sample size\nassume any cross stops the trial\n\n")
  j <- length(x$theta)
  sump <- 1:j

  for (m in 1:j)
  {
    sump[m] <- sum(x$upper$prob[, m])
  }

  y <- round(cbind(x$theta, t(x$upper$prob), sump, x$en), 4)
  if (x$n.fix != 1) {
    y[, x$k + 3] <- round(y[, x$k + 3], 1)
  }
  rownames(y) <- rep(" ", j)
  colnames(y) <- c("Theta", 1:x$k, "Total", "E{N}")
  cat("Upper boundary (power or Type I Error)\n")
  cat("          Analysis\n")
  print(y)
  if (x$test.type > 1) {
    for (m in 1:j)
    {
      sump[m] <- sum(x$lower$prob[, m])
    }
    y <- round(cbind(x$theta, t(x$lower$prob), sump), 4)
    rownames(y) <- rep(" ", j)
    colnames(y) <- c("Theta", 1:x$k, "Total")
    if (x$test.type %in% c(7, 8)) {
      cat("\nFutility boundary\n")
    } else {
      cat("\nLower boundary (futility or Type II Error)\n")
    }
    cat("          Analysis\n")
    print(y)
  }
  if (x$test.type %in% c(7, 8)) {
    for (m in 1:j)
    {
      sump[m] <- sum(x$harm$prob[, m])
    }
    y <- round(cbind(x$theta, t(x$harm$prob), sump), 4)
    rownames(y) <- rep(" ", j)
    colnames(y) <- c("Theta", 1:x$k, "Total")
    cat("\nHarm boundary\n")
    cat("          Analysis\n")
    print(y)
  }
  invisible(x)
}

# print.nSurvival roxy [sinew] ----
#' @rdname nSurvival
#' @export
# print.nSurvival function [sinew] ----
print.nSurvival <- function(x, ...) {
  if (!inherits(x, "nSurvival")) stop("print.nSurvival: primary argument must have class nSurvival")
  cat("Fixed design, two-arm trial with time-to-event\n")
  cat("outcome (Lachin and Foulkes, 1986).\n")
  cat("Study duration (fixed):          Ts=", x$Ts, "\n", sep = "")
  cat("Accrual duration (fixed):        Tr=", x$Tr, "\n", sep = "")
  if (x$entry == "unif") {
    cat('Uniform accrual:              entry="unif"\n')
  } else {
    cat('Exponential accrual:          entry="expo"\n')
    cat("Accrual shape parameter:      gamma=", round(x$gamma, 3), "\n", sep = "")
  }
  cat("Control median:      log(2)/lambda1=", round(log(2) / x$lambda1, 1), "\n", sep = "")
  cat("Experimental median: log(2)/lambda2=", round(log(2) / x$lambda2, 1), "\n", sep = "")
  if (x$eta == 0) {
    cat("Censoring only at study end (eta=0)\n")
  } else {
    cat("Censoring median:        log(2)/eta=", round(log(2) / x$eta, 1), "\n", sep = "")
  }
  cat("Control failure rate:       lambda1=", round(x$lambda1, 3), "\n", sep = "")
  cat("Experimental failure rate:  lambda2=", round(x$lambda2, 3), "\n", sep = "")
  cat("Censoring rate:                 eta=", round(x$eta, 3), "\n", sep = "")
  cat("Power:                 100*(1-beta)=", (1 - x$beta) * 100, "%\n", sep = "")
  cat("Type I error (", x$sided, "-sided):   100*alpha=", 100 * x$alpha, "%\n", sep = "")
  if (x$ratio == 1) {
    cat("Equal randomization:          ratio=1\n")
  } else {
    cat("Randomization (Exp/Control):  ratio=", x$ratio, "\n", sep = "")
  }
  if (x$type == "rr") {
    cat("Sample size based on hazard ratio=", round(x$lambda2 / x$lambda1, 3), ' (type="rr")\n', sep = "")
  } else {
    cat("Sample size based on risk difference=", round(x$lambda1 - x$lambda2, 3), ' (type="rd")\n', sep = "")
    if (x$approx) {
      cat("Sample size based on H1 variance only:  approx=TRUE\n")
    } else {
      cat("Sample size based on H0 and H1 variance: approx=FALSE\n")
    }
  }
  cat("Sample size (computed):           n=", 2 * ceiling(x$n / 2), "\n", sep = "")
  cat("Events required (computed): nEvents=", ceiling(x$nEvents), "\n", sep = "")
  invisible(x)
}

# Old version of gsBoundSummary is now gsBoundSummary0()
# This is not exported, but is called by the new version of gsBoundSummary() below
gsBoundSummaryUsesHR <- function(x, deltaname) {
  if (is.null(deltaname)) {
    deltaname <- if ("gsSurv" %in% class(x) || isTRUE(x$nFixSurv > 0)) "HR" else "delta"
  }

  isTRUE(x$nFixSurv > 0) || "gsSurv" %in% class(x) || isTRUE(toupper(deltaname) == "HR")
}

gsBoundSummary0 <- function(
    x, deltaname = NULL, logdelta = FALSE, Nname = NULL, digits = 4, ddigits = 2, tdigits = 0, timename = "Month",
    prior = normalGrid(mu = x$delta / 2, sigma = 10 / sqrt(x$n.fix)),
    POS = FALSE, ratio = NULL, exclude = c("B-value", "Spending", "CP", "CP H1", "PP", "No futility"), r = 18, ...) {
  k <- x$k
  if (is.null(Nname)) {
    if (x$n.fix == 1) {
      Nname <- "N/Fixed design N"
    } else {
      Nname <- "N"
    }
  }
  if (is.null(deltaname)) {
    if ("gsSurv" %in% class(x) || x$nFixSurv > 0) {
      deltaname <- "HR"
    } else {
      deltaname <- "delta"
    }
  }
  hr_summary <- gsBoundSummaryUsesHR(x, deltaname)
  # delta values corresponding to x$theta
  delta <- x$delta0 + (x$delta1 - x$delta0) * x$theta / x$delta
  if (logdelta || "gsSurv" %in% class(x)) delta <- exp(delta)
  # ratio is only used for RR and HR calculations at boundaries
  if ("gsSurv" %in% class(x)) {
    ratio <- x$ratio
  } else if (is.null(ratio)) ratio <- 1
  # delta values at bounds
  # note that RR and HR are treated specially
  if (x$test.type > 1) {
    if (hr_summary) {
      deltafutility <- gsHR(x = x, i = 1:x$k, z = x$lower$bound[1:x$k], ratio = ratio)
    } else if (tolower(deltaname) == "rr") {
      deltafutility <- gsRR(x = x, i = 1:x$k, z = x$lower$bound[1:x$k], ratio = ratio)
    } else {
      deltafutility <- gsDelta(x = x, i = 1:x$k, z = x$lower$bound[1:x$k])
      if (logdelta == TRUE) deltafutility <- exp(deltafutility)
    }
  }
  # delta values at harm bounds for test.type 7/8
  if (x$test.type %in% c(7, 8)) {
    if (hr_summary) {
      deltaharm <- gsHR(x = x, i = 1:x$k, z = x$harm$bound[1:x$k], ratio = ratio)
    } else if (tolower(deltaname) == "rr") {
      deltaharm <- gsRR(x = x, i = 1:x$k, z = x$harm$bound[1:x$k], ratio = ratio)
    } else {
      deltaharm <- gsDelta(x = x, i = 1:x$k, z = x$harm$bound[1:x$k])
      if (logdelta == TRUE) deltaharm <- exp(deltaharm)
    }
  }
  if (hr_summary) {
    deltaefficacy <- gsHR(x = x, i = 1:x$k, z = x$upper$bound[1:x$k], ratio = ratio)
  } else if (tolower(deltaname) == "rr") {
    deltaefficacy <- gsRR(x = x, i = 1:x$k, z = x$upper$bound[1:x$k], ratio = ratio)
  } else {
    deltaefficacy <- gsDelta(x = x, i = 1:x$k, z = x$upper$bound[1:x$k])
    if (logdelta == TRUE) deltaefficacy <- exp(deltaefficacy)
  }
  # create delta names for boundary crossing probabilities
  deltanames <- paste("P(Cross) if ", deltaname, "=", round(delta, ddigits), sep = "")
  pframe <- NULL
  for (i in 1:length(x$theta)) pframe <- rbind(pframe, data.frame("Value" = deltanames[i], "Efficacy" = cumsum(x$upper$prob[, i]), i = 1:x$k))
  if (x$test.type > 1) {
    pframe2 <- NULL
    for (i in 1:length(x$theta)) pframe2 <- rbind(pframe2, data.frame("Futility" = cumsum(x$lower$prob[, i])))
    pframe <- data.frame("Value" = pframe[, 1], pframe2, pframe[, -1])
  }
  if (x$test.type %in% c(7, 8)) {
    pframe3 <- NULL
    for (theta_index in seq_along(x$theta)) {
      pframe3 <- rbind(pframe3, data.frame("Harm" = cumsum(x$harm$prob[, theta_index])))
    }
    pframe <- data.frame(pframe, pframe3)
    if (!("No futility" %in% exclude)) {
      harm_probability <- gsProbability(
        k = x$k, theta = x$theta, n.I = x$n.I,
        a = x$harm$bound, b = x$upper$bound, r = r
      )$lower$prob
      no_futility <- pframe
      no_futility$Value <- sub("P(Cross)", "P(Cross, no futility)", pframe$Value, fixed = TRUE)
      no_futility[c("Efficacy", "Futility")] <- NA_real_
      no_futility$Harm <- unlist(lapply(seq_along(x$theta), function(theta_index) {
        cumsum(harm_probability[, theta_index])
      }), use.names = FALSE)
      pframe <- rbind(pframe, no_futility)
    }
  }
  cp_at <- function(theta, label) {
    cp <- data.frame(gsBoundCP(x, theta = theta, r = r))
    if (x$test.type %in% c(7, 8)) {
      colnames(cp) <- c("Futility", "Efficacy", "Harm")
    } else if (x$test.type > 1) {
      colnames(cp) <- c("Futility", "Efficacy")
    } else {
      colnames(cp) <- "Efficacy"
    }
    data.frame(cp, "Value" = label, i = seq_len(x$k - 1))
  }
  if ("CP" %in% exclude || x$k == 1) {
    cp <- NULL
  } else {
    cp <- cp_at("thetahat", "CP")
  }
  if ("CP H1" %in% exclude || x$k == 1) {
    cp1 <- NULL
  } else {
    cp1 <- cp_at(x$delta, "CP H1")
  }
  if ("PP" %in% exclude || x$k == 1) {
    pp <- NULL
  } else {
    # predictive probability at each bound (NA where an analysis has no bound)
    pp_at <- function(bound) {
      vapply(seq_len(x$k - 1), function(i) {
        if (!is.finite(bound[i])) return(NA_real_)
        gsPP(x = x, i = i, zi = bound[i], theta = prior$z, wgts = prior$wgts, r = r, total = TRUE)
      }, numeric(1))
    }
    Efficacy <- pp_at(x$upper$bound)
    if (x$test.type > 1) {
      Futility <- pp_at(x$lower$bound)
    } else {
      Futility <- NULL
    }
    # Harm PP for test.type 7/8
    if (x$test.type %in% c(7, 8)) {
      HarmPP <- pp_at(x$harm$bound)
    } else {
      HarmPP <- NULL
    }
    # cbind() required here to drop Futility/Harm column when it is NULL
    pp <- data.frame(cbind(Efficacy, Futility, Harm = HarmPP, i = 1:(x$k - 1)))
    pp$Value <- "PP"
  }
  # start a frame for other statistics
  # z at bounds
  statframe <- data.frame("Value" = "Z", "Efficacy" = x$upper$bound, i = 1:x$k)
  if (x$test.type > 1) statframe <- data.frame(statframe, "Futility" = x$lower$bound)
  if (x$test.type %in% c(7, 8)) statframe <- data.frame(statframe, "Harm" = x$harm$bound)
  # add nominal p-values at each bound
  tem <- data.frame("Value" = "p (1-sided)", "Efficacy" = stats::pnorm(x$upper$bound, lower.tail = FALSE), i = 1:x$k)
  if (x$test.type == 2) tem <- data.frame(tem, "Futility" = stats::pnorm(x$lower$bound, lower.tail = TRUE))
  if (x$test.type > 2) tem <- data.frame(tem, "Futility" = stats::pnorm(x$lower$bound, lower.tail = FALSE))
  if (x$test.type %in% c(7, 8)) tem$Harm <- stats::pnorm(x$harm$bound, lower.tail = FALSE)
  statframe <- rbind(statframe, tem)
  # delta values at bounds
  tem <- data.frame("Value" = paste("~", deltaname, " at bound", sep = ""), "Efficacy" = deltaefficacy, i = 1:x$k)
  if (x$test.type > 1) tem$Futility <- deltafutility
  if (x$test.type %in% c(7, 8)) tem$Harm <- deltaharm
  statframe <- rbind(statframe, tem)

  # spending
  tem <- data.frame("Value" = "Spending", i = 1:x$k, "Efficacy" = x$upper$spend)
  if (x$test.type > 1) tem$Futility <- x$lower$spend
  if (x$test.type %in% c(7, 8)) tem$Harm <- x$harm$spend
  statframe <- rbind(statframe, tem)
  # B-values
  tem <- data.frame("Value" = "B-value", i = 1:x$k, "Efficacy" = gsBValue(x = x, z = x$upper$bound, i = 1:x$k))
  if (x$test.type > 1) tem$Futility <- gsBValue(x = x, i = 1:x$k, z = x$lower$bound)
  if (x$test.type %in% c(7, 8)) tem$Harm <- gsBValue(x = x, i = 1:x$k, z = x$harm$bound)
  statframe <- rbind(statframe, tem)
  # put it all together
  statframe <- rbind(statframe, cp, cp1, pp, pframe)
  # exclude rows not wanted
  statframe <- statframe[!(statframe$Value %in% exclude), ]
  # sort by analysis
  statframe <- statframe[order(statframe$i), ]
  # Build annotations independently of the selected boundary statistics.
  # A block must accommodate the longer of the two columns of information.
  aname <- paste("IA ", 1:x$k, ": ", round(100 * x$timing, 0), "%", sep = "")
  aname[x$k] <- "Final"
  annotations <- as.list(aname)
  # sample size, events or information at analyses
  if (!("gsSurv" %in% class(x))) {
    if (x$n.fix > 1) N <- ceiling(x$n.I) else N <- round(x$n.I, 2)
    if (Nname == "Information") N <- round(x$n.I, 2)
    # Check if calendar time T is provided (for non-gsSurv objects like gsNB)
    if (inherits(x, "gsNB") && !is.null(x$T)) {
      Time <- round(x$T, tdigits)
    }
  } else {
    event_counts <- gsRoundNearInteger(x$n.I)
    experimental_n <- gsRoundNearInteger(rowSums(x$eNE))
    control_n <- gsRoundNearInteger(rowSums(x$eNC))
    if (x$ratio == 1) N <- 2 * ceiling(experimental_n) else N <- ceiling(experimental_n) + ceiling(control_n)
    Time <- round(x$T, tdigits)
  }
  for (i in seq_len(k)) {
    annotations[[i]] <- c(annotations[[i]], paste0(Nname, ": ", N[i]))
    if (inherits(x, "gsSurv")) {
      annotations[[i]] <- c(annotations[[i]], paste("Events:", ceiling(event_counts[i])))
    }
    if (inherits(x, "gsSurv") || (inherits(x, "gsNB") && !is.null(x$T))) {
      annotations[[i]] <- c(annotations[[i]], paste0(timename, ": ", Time[i]))
    }
  }
  # add POS and predictive POS, if requested
  if (POS) {
    if (x$k == 1) {
      trial_pos <- sum(
        prior$wgts * stats::pnorm(
          prior$z * sqrt(x$n.I[1]) - x$upper$bound[1]
        )
      )
      annotations[[1]] <- c(annotations[[1]], paste0(
        "Trial POS: ", round(100 * trial_pos, 1), "%"
      ))
    } else {
      ppos <- rep("", x$k)
      for (i in seq_len(x$k - 1)) {
        ppos[i] <- paste(
          "Post IA POS: ",
          as.character(round(100 * gsCPOS(
            i = i, x = x, theta = prior$z, wgts = prior$wgts
          ), 1)),
          "%",
          sep = ""
        )
      }
      annotations[[1]] <- c(annotations[[1]], paste(
        "Trial POS: ",
        as.character(round(100 * gsPOS(
          x = x, theta = prior$z, wgts = prior$wgts
        ), 1)),
        "%",
        sep = ""
      ))
      for (i in seq_len(k - 1L)) annotations[[i]] <- c(annotations[[i]], ppos[i])
    }
  }
  blocks <- lapply(seq_len(k), function(i) {
    block <- statframe[statframe$i == i, , drop = FALSE]
    n <- max(nrow(block), length(annotations[[i]]))
    if (n > nrow(block)) {
      pad <- statframe[rep(NA_integer_, n - nrow(block)), , drop = FALSE]
      pad$Value <- ""
      pad$i <- i
      block <- rbind(block, pad)
    }
    block$Analysis <- c(annotations[[i]], rep("", n - length(annotations[[i]])))
    block
  })
  statframe <- do.call(rbind, blocks)
  rownames(statframe) <- NULL
  # add futility and harm columns to data frame
  if (x$test.type %in% c(7, 8)) {
    # Order: Harm, Futility, Efficacy
    harm_col_idx <- which(names(statframe) == "Harm")
    fut_col_idx <- which(names(statframe) == "Futility")
    eff_col_idx <- which(names(statframe) == "Efficacy")
    scol <- c(1, harm_col_idx, fut_col_idx, eff_col_idx)
  } else {
    scol <- c(1, 2, if (x$test.type > 1) {
      4
    } else {
      NULL
    })
  }
  # Keep analysis index for NA masking before dropping it
  analysis_i <- statframe$i
  rval <- statframe[c(ncol(statframe), scol)]
  rval$Efficacy <- round(rval$Efficacy, digits)
  if (x$test.type > 1) rval$Futility <- round(rval$Futility, digits)
  if (x$test.type %in% c(7, 8)) rval$Harm <- round(rval$Harm, digits)

  # Mask every characteristic for inactive bounds as NA based on
  # testUpper/testLower/testHarm, including cumulative P(Cross) rows.
  inactive_upper <- which(gsBoundDisplayInactive(x$upper, x$testUpper))
  if (length(inactive_upper) > 0 && "Efficacy" %in% names(rval)) {
    rval$Efficacy[analysis_i %in% inactive_upper] <- NA
  }
  inactive_lower <- which(gsBoundDisplayInactive(x$lower, x$testLower))
  if (length(inactive_lower) > 0 && "Futility" %in% names(rval)) {
    rval$Futility[analysis_i %in% inactive_lower] <- NA
  }
  inactive_harm <- which(gsBoundDisplayInactive(x$harm, x$testHarm))
  if (length(inactive_harm) > 0 && "Harm" %in% names(rval)) {
    rval$Harm[analysis_i %in% inactive_harm] <- NA
  }

  class(rval) <- c("gsBoundSummary", "data.frame")
  attr(rval, "analysis_i") <- analysis_i
  if (any(grepl("^P\\(Cross, no futility\\)", rval$Value))) {
    attr(rval, "footnote") <- paste(
      "No-futility rows give harm crossing probabilities ignoring futility stopping, retaining earlier harm and efficacy stops.",
      "They are not actual stopping probabilities and must not be added to other boundary probabilities."
    )
  }
  if ("gsSurv" %in% class(x) && !is.null(x$method)) {
    attr(rval, "method") <- x$method
  }
  return(rval)
}
# gsBoundSummary roxy [sinew] ----
#' @title Bound Summary and Z-transformations
#' @details For survival designs, \code{summary()} identifies the stored
#' sample size/power calculation method, when available. The method is not
#' displayed by \code{gsBoundSummary()}. Each analysis block accommodates
#' both its annotations and the selected boundary statistics, padding the
#' shorter side. Padding has an empty \code{Value} and missing numeric values;
#' the print method displays these cells as blanks.
#' @description  A tabular summary of a group sequential design's bounds and their properties
#' are often useful. The 'vintage' \code{print.gsDesign()} function provides a
#' complete but minimally formatted summary of a group sequential design
#' derived by \code{gsDesign()}. A brief description of the overall design can
#' also be useful (\code{summary.gsDesign()}.  A tabular summary of boundary
#' characteristics oriented only towards LaTeX output is produced by
#' \code{\link{xtable.gsSurv}}. More flexibility is provided by
#' \code{gsBoundSummary()} which produces a tabular summary of a
#' user-specifiable set of package-provided boundary properties in a data
#' frame.  This can also be used to along with functions such as
#' \code{\link{print.data.frame}()}, \code{\link{write.table}()},
#' \code{\link{write.csv}()}, \code{\link{write.csv2}()} or, from the RTF
#' package, \code{addTable.RTF()} (from the rtf package) to produce console or
#' R Markdown output or output to a variety of file types. \code{xprint()} is
#' provided for LaTeX output by setting default options for
#' \code{\link[xtable]{print.xtable}} when producing tables summarizing design
#' bounds.
#' Single-analysis fixed designs are supported; interim-only characteristics
#' such as conditional and predictive power are omitted when \code{k = 1}.
#'
#' Individual transformation of z-value test statistics for interim and final
#' analyses are obtained from \code{gsBValue()}, \code{gsDelta()},
#' \code{gsHR()} and \code{gsCPz()} for B-values, approximate treatment effect
#' (see details), approximate hazard ratio and conditional power, respectively.
#'
#' The \code{print.gsDesign} function is intended to provide an easier output
#' to review than is available from a simple list of all the output components.
#' The \code{gsBoundSummary} function is intended to provide a summary of
#' boundary characteristics that is often useful for evaluating boundary
#' selection; this outputs an extension of the \code{data.frame} class that
#' sets up default printing without row names using
#' \code{print.gsBoundSummary}. \code{summary.gsDesign}, on the other hand,
#' provides a summary of the overall design at a higher level; this provides
#' characteristics not included in the \code{gsBoundSummary} summary and no
#' detail concerning interim analysis bounds.
#'
#' In brief, the computed descriptions of group sequential design bounds are as
#' follows: \code{Z:} Standardized normal test statistic at design bound.
#'
#' \code{p (1-sided):} 1-sided p-value for \code{Z}. This will be computed as
#' the probability of a greater EXCEPT for lower bound when a 2-sided design is
#' being summarized.
#'
#' \code{delta at bound:} Approximate value of the natural parameter at the
#' bound. The approximate standardized effect size at the bound is generally
#' computed as \code{Z/sqrt(n)}. Calling this \code{theta}, this is translated
#' to the \code{delta} using the values \code{delta0} and \code{delta1} from
#' the input \code{x} by the formula \code{delta0 +
#' (delta1-delta0)/theta1*theta} where \code{theta1} is the alternate
#' hypothesis value of the standardized parameter. Note that this value will be
#' exponentiated in the case of relative risks, hazard ratios or when the user
#' specifies \code{logdelta=TRUE}. In the case of hazard ratios, the value is
#' computed instead by \code{gsHR()} to be consistent with
#' \code{plot.gsDesign()}. Similarly, the value is computed by \code{gsRR()}
#' when the relative risk is the natural parameter.
#' For HR summaries with \code{logdelta = TRUE} (or class \code{gsSurv}),
#' missing \code{x$hr0} and \code{x$hr} are recovered from
#' \code{exp(x$delta0)} and \code{exp(x$delta1)}, respectively, when finite
#' and positive. This preserves the null HR and effect direction when a
#' survival design is reconstructed with \code{gsDesign()}. Explicit HR
#' fields take precedence. If the null HR cannot be recovered, a warning
#' is issued and HR at bound calculations assume \code{hr0 = 1}.
#'
#' \code{Spending: }Incremental error spending at each given analysis. For
#' asymmetric designs, futility bound will have beta-spending summarized.
#' Efficacy bound always has alpha-spending summarized.
#' For types 7 and 8, harm spending is calibrated under the null ignoring
#' futility stopping (but retaining efficacy stopping); capping at an active
#' futility bound can reduce attained spending. It need not equal the
#' increment in the reported harm crossing probability.
#'
#' \code{B-value: }\code{sqrt(t)*Z} where \code{t} is the proportion of
#' information at the analysis divided by the final analysis planned
#' information. The expected value for B-values is directly proportional to
#' \code{t}.
#'
#' \code{CP: }Conditional power under the estimated treatment difference
#' assuming the interim Z-statistic is at the study bound
#'
#' \code{CP H1: }Conditional power under the alternate hypothesis treatment
#' effect assuming the interim test statistic is at the study bound.
#'
#' \code{PP: }Predictive power assuming the interim test statistic is at the
#' study bound and the input prior distribution for the standardized effect
#' size. This is the conditional power averaged across the posterior
#' distribution for the treatment effect given the interim test statistic
#' value. \code{P{Cross if delta=xx}: }For each of the parameter values in
#' \code{x}, the probability of crossing either bound given that treatment
#' effect is computed. This value is cumulative for each bound. For example,
#' the probability of crossing the efficacy bound at or before the analysis of
#' interest. All boundary crossing probabilities assume all active
#' stopping rules are followed, including futility for a non-binding design.
#' Every characteristic for a bound,
#' including its cumulative crossing probability, is shown as \code{NA} at an
#' analysis where that bound is inactive. The underlying probability arrays on
#' \code{x} retain the cumulative crossing information.
#'
#' \code{P(Cross, no futility): }Optional rows for types 7 and 8, omitted
#' by default through \code{exclude = "No futility"}. These rows contain
#' only Harm values: crossing probabilities at the fixed design boundaries
#' with futility stopping ignored, retaining earlier harm and efficacy stops.
#' Under the null, these describe the harm calibration probability, which may
#' fall below cumulative spending when a cap binds; any shortfall is carried
#' to later active harm looks. Under other parameter values, they describe
#' a hypothetical monitoring procedure, not a calibration target or the
#' actual stopping probability. Do not add these values to ordinary
#' \code{P(Cross)} values. Console, \code{lt()}, RTF, and \code{xprint()}
#' output include an explanatory note when these rows are requested.
#' For example, use
#' \code{exclude = c("B-value", "Spending", "CP", "CP H1", "PP")}
#' to add these rows while retaining the other default exclusions.
#'
#' @param x An item of class \code{gsDesign} or \code{gsSurv}, except for
#' \code{print.gsBoundSummary()} where \code{x} is an object created by
#' \code{gsBoundSummary()} and \code{xprint()} which is used with \code{xtable}
#' (see examples)
#' @param object An item of class \code{gsDesign} or \code{gsSurv}
#' @param information indicator of whether \code{n.I} in \code{object}
#' represents statistical information rather than sample size or event counts.
#' @param timeunit Text string with time units used for time-to-event designs
#' created with \code{gsSurv()}
#' @param deltaname Natural parameter name. If default \code{NULL} is used,
#' routine will default to \code{"HR"} when class is \code{gsSurv} or if
#' \code{nFixSurv} was input when creating \code{x} with \code{gsDesign()}.
#' Changing the label does not convert a hazard ratio to vaccine or
#' prevention efficacy. Use \code{\link{VEtable}} for VE or PE at the
#' bounds of a type 4 survival plan.
#' @param logdelta Indicates whether natural parameter is the natural logarithm
#' of the actual parameter. For example, the relative risk or odds-ratio would
#' be put on the logarithmic scale since the asymptotic behavior is 'more
#' normal' than a non-transformed value. As with \code{deltaname}, the default
#' will be changed to true if \code{x} has class \code{gsDesign} or if
#' \code{nFixSurv>0} was input when \code{x} was created by \code{gsDesign()};
#' that is, the natural parameter for a time-to-event endpoint will be on the
#' logarithmic scale.
#' @param Nname This will normally be changed to \code{"N"} or, if a
#' time-to-event endpoint is used, \code{"Events"}. Other immediate possibility
#' are \code{"Deaths"} or \code{"Information"}.
#' @param digits Number of digits past the decimal to be printed in the body of
#' the table.
#' @param ddigits Number of digits past the decimal to be printed for the
#' natural parameter delta.
#' @param tdigits Number of digits past the decimal point to be shown for
#' estimated timing of each analysis.
#' @param timename Text string indicating time unit.
#' @param prior A prior distribution for the standardized effect size. Must be
#' of the format produced by \code{normalGrid()}, but can reflect an arbitrary
#' prior distribution. The default reflects a normal prior centered half-way
#' between the null and alternate hypothesis with the variance being equivalent
#' to the treatment effect estimate if 1 percent of the sample size for a fixed
#' design were sampled. The prior is intended to be relatively uninformative.
#' This input will only be applied if \code{POS=TRUE} is input.
#' @param ratio Sample size ratio assumed for experimental to control treatment
#' group sample sizes. This only matters when \code{x} for a binomial or
#' time-to-event endpoint where \code{gsRR} or \code{gsHR} are used for
#' approximating the treatment effect if a test statistic falls on a study
#' bound.
#' @param exclude A list of test statistics to be excluded from design boundary
#' summary produced; see details or examples for a list of all possible output
#' values. A value of \code{NULL} produces all available summaries.
#' The default includes \code{"No futility"}, suppressing the optional
#' harm calibration rows; omit this entry to request them.
#' Excluded conditional and predictive power quantities are not computed.
#' @param add.to.row Optional row additions passed to \code{xtable::print.xtable()}.
#' The no-futility explanation, when present, is appended to these additions.
#' @param POS This is an indicator of whether or not probability of success
#' (POS) should be estimated at baseline or at each interim based on the prior
#' distribution input in \code{prior}. The prior probability of success before
#' the trial starts is the power of the study averaged over the prior
#' distribution for the standardized effect size. The POS after an interim
#' analysis assumes the interim test statistic is an unknown value between the
#' futility and efficacy bounds. Based on this, a posterior distribution for
#' the standardized parameter is computed and the conditional power of the
#' trial is averaged over this posterior distribution.
#' @param r See \code{\link{gsDesign}}. This is an integer used to control the
#' degree of accuracy of group sequential calculations which will normally not
#' be changed.
#' @param alpha If used, a vector of alternate alpha-levels to print boundaries
#' for. Only works with non-binding test types 1, 4, 6, and 8. If specified,
#' efficacy bound
#' columns are headed by individual alpha levels. The alpha level of the input
#' design is always included as the first column. Alternate alpha levels retain
#' the efficacy testing schedule in \code{x$testUpper}. Binding lower bound
#' designs, including test type 7, are not supported for alternate alpha
#' summaries because they do not satisfy the non-binding framework used for
#' Maurer--Bretz graphical multiple testing.
#' @param row.names indicator of whether or not to print row names
#' @param include.rownames indicator of whether or not to include row names in
#' output.
#' @param hline.after table lines after which horizontal separation lines
#' should be set; default is to put lines between each analysis as well as at
#' the top and bottom of the table.
#' @param z A vector of z-statistics
#' @param i A vector containing the analysis for each element in \code{z}; each
#' element must be in 1 to \code{x$k}, inclusive
#' @param theta A scalar value representing the standardized effect size used
#' for conditional power calculations; see \code{gsDesign}; if NULL,
#' conditional power is computed at the estimated interim treatment effect
#' based on \code{z}
#' @param ylab Used when functions are passed to \code{plot.gsDesign} to
#' establish default y-axis labels
#' @param ... This allows many optional arguments that are standard when
#' calling \code{plot} for \code{gsBValue}, \code{gsDelta}, \code{gsHR},
#' \code{gsRR} and \code{gsCPz}
#' @return \code{gsBValue()}, \code{gsDelta()}, \code{gsHR()} and
#' \code{gsCPz()} each returns a vector containing the B-values, approximate
#' treatment effect (see details), approximate hazard ratio and conditional
#' power, respectively, for each value specified by the interim test statistics
#' in \code{z} at interim analyses specified in \code{i}.
#'
#' \code{summary} returns a text string summarizing the design at a high level.
#' This may be used with \code{gsBoundSummary} for a nicely formatted, concise
#' group sequential design description.
#'
#' \code{gsBoundSummary} returns a table in a data frame providing a variety of
#' boundary characteristics. The tabular format makes formatting particularly
#' amenable to place in documents either through direct creation of readable by
#' Word (see the \code{rtf} package) or to a csv format readable by spreadsheet
#' software using \code{write.csv}.
#'
#' \code{print.gsDesign} prints an overall summary a group sequential design.
#' While the design description is complete, the format is not as `document
#' friendly' as \code{gsBoundSummary}.
#'
#' \code{print.gsBoundSummary} is a simple extension of \code{print.data.frame}
#' intended for objects created with \code{gsBoundSummary}. The only extension
#' is to make the default to not print row names. This is probably `not good R
#' style' but may be helpful for many lazy R programmers like the author.
#' @examples
#' library(ggplot2)
#' # survival endpoint using gsSurv
#' # generally preferred over nSurv since time computations are shown
#' xgs <- gsSurv(lambdaC = .2, hr = .5, eta = .1, T = 2, minfup = 1.5)
#' gsBoundSummary(xgs, timename = "Year", tdigits = 1)
#' summary(xgs)
#'
#' # survival endpoint using nSurvival
#' # NOTE: generally recommend gsSurv above for this!
#' ss <- nSurvival(
#'   lambda1 = .2, lambda2 = .1, eta = .1, Ts = 2, Tr = .5,
#'   sided = 1, alpha = .025, ratio = 2
#' )
#' xs <- gsDesign(nFixSurv = ss$n, n.fix = ss$nEvents, delta1 = log(ss$lambda2 / ss$lambda1))
#' gsBoundSummary(xs, logdelta = TRUE, ratio = ss$ratio)
#' # generate some of the above summary statistics for the upper bound
#' z <- xs$upper$bound
#' # B-values
#' gsBValue(z = z, i = 1:3, x = xs)
#' # hazard ratio
#' gsHR(z = z, i = 1:3, x = xs)
#' # conditional power at observed treatment effect
#' gsCPz(z = z[1:2], i = 1:2, x = xs)
#' # conditional power at H1 treatment effect
#' gsCPz(z = z[1:2], i = 1:2, x = xs, theta = xs$delta)
#'
#' # information-based design
#' xinfo <- gsDesign(delta = .3, delta1 = .3)
#' gsBoundSummary(xinfo, Nname = "Information")
#'
#' # show all available boundary descriptions
#' gsBoundSummary(xinfo, Nname = "Information", exclude = NULL)
#'
#' # add intermediate parameter value
#' xinfo <- gsProbability(d = xinfo, theta = c(0, .15, .3))
#' class(xinfo) # note this is still as gsDesign class object
#' gsBoundSummary(xinfo, Nname = "Information")
#'
#' # now look at a binomial endpoint; specify H0 treatment difference as p1-p2=.05
#' # now treatment effect at bound (say, thetahat) is transformed to
#' # xp$delta0 + xp$delta1*(thetahat-xp$delta0)/xp$delta
#' np <- nBinomial(p1 = .15, p2 = .10)
#' xp <- gsDesign(n.fix = np, endpoint = "Binomial", delta1 = .05)
#' summary(xp)
#' gsBoundSummary(xp, deltaname = "p[C]-p[E]")
#' # estimate treatment effect at lower bound
#' # by setting delta0=0 (default) and delta1 above in gsDesign
#' # treatment effect at bounds is scaled to these differences
#' # in this case, this is the difference in event rates
#' gsDelta(z = xp$lower$bound, i = 1:3, xp)
#'
#' # binomial endpoint with risk ratio estimates
#' n.fix <- nBinomial(p1 = .3, p2 = .15, scale = "RR")
#' xrr <- gsDesign(k = 2, n.fix = n.fix, delta1 = log(.15 / .3), endpoint = "Binomial")
#' gsBoundSummary(xrr, deltaname = "RR", logdelta = TRUE)
#' gsRR(z = xp$lower$bound, i = 1:3, xrr)
#' plot(xrr, plottype = "RR")
#'
#' # delta is odds-ratio: sample size slightly smaller than for relative risk or risk difference
#' n.fix <- nBinomial(p1 = .3, p2 = .15, scale = "OR")
#' xOR <- gsDesign(k = 2, n.fix = n.fix, delta1 = log(.15 / .3 / .85 * .7), endpoint = "Binomial")
#' gsBoundSummary(xOR, deltaname = "OR", logdelta = TRUE)
#'
#' # for nice LaTeX table output, use xprint
#' xprint(xtable::xtable(gsBoundSummary(xOR, deltaname = "OR", logdelta = TRUE),
#'   caption = "Table caption."
#' ))
#' @note The gsDesign technical manual is available at
#'   \url{https://keaven.github.io/gsd-tech-manual/}.
#' @author Keaven Anderson \email{keaven_anderson@@merck.com}
#' @seealso \link{gsDesign}, \link{plot.gsDesign},
#' \code{\link{gsProbability}}, \code{\link{xtable.gsSurv}}
#' @references Jennison C and Turnbull BW (2000), \emph{Group Sequential
#' Methods with Applications to Clinical Trials}. Boca Raton: Chapman and Hall.
#' @keywords design
#' @aliases print.gsDesign summary.gsDesign
#' @rdname gsBoundSummary
#' @export
#' @importFrom stats pnorm
# gsBoundSummary function [sinew] ----
gsBoundSummary <- function(
    x,
    deltaname = NULL,
    logdelta = FALSE,
    Nname = NULL,
    digits = 4,
    ddigits = 2,
    tdigits = 0,
    timename = "Month",
    prior = normalGrid(mu = x$delta / 2, sigma = 10 / sqrt(x$n.fix)),
    POS = FALSE,
    ratio = NULL,
    exclude = c("B-value", "Spending", "CP", "CP H1", "PP", "No futility"),
    r = 18,
    alpha = NULL,
    ...) {
  if (gsBoundSummaryUsesHR(x, deltaname)) {
    if (inherits(x, "gsSurv") && !is.null(deltaname) && toupper(deltaname) %in% c("VE", "PE")) {
      stop(
        "gsBoundSummary: deltaname labels hazard ratios. Use VEtable() for VE or PE.",
        call. = FALSE
      )
    }
    # gsDesign() retains natural scale parameters, but not survival HR fields.
    # Only interpret these as log HRs when the summary uses the log scale.
    if (logdelta || inherits(x, "gsSurv")) {
      for (field in c("hr0", "hr")) {
        delta <- x[[if (field == "hr0") "delta0" else "delta1"]]
        if (is.null(x[[field]]) && is.numeric(delta) && length(delta) == 1L &&
            is.finite(delta) && is.finite(exp(delta)) && exp(delta) > 0) {
          x[[field]] <- exp(delta)
        }
      }
    }
    if (is.null(x$hr0)) {
      warning("gsBoundSummary: hr0 is not present; using hr0 = 1 for HR at bound calculations.", call. = FALSE)
    }
  }

  # Get initial table
  out <- gsBoundSummary0(
    x, deltaname, logdelta, Nname, digits, ddigits, tdigits, timename,
    exclude = exclude, POS = POS, ratio = ratio, r = r, prior = prior
  )
  footnote <- attr(out, "footnote")
  analysis_i <- attr(out, "analysis_i")
  attr(out, "analysis_i") <- NULL
  # Return unchanged if alpha is NULL or if test.type is not supported
  if (is.null(alpha)) {
    return(out)
  }
  if (!(x$test.type %in% c(1, 4, 6, 8))) {
    message("Alternate alpha levels only available for non-binding test.type 1, 4, 6, and 8. Ignoring alpha levels.")
    return(out)
  }

  # Input validation for alpha
  if (!is.vector(alpha) || !is.numeric(alpha)) {
    stop("alpha must be NULL or a numeric vector with values strictly between 0 and 1 - x$beta")
  }

  if (!all(alpha > 0)) {
    stop("alpha must be NULL or a numeric vector with values strictly between 0 and 1 - x$beta")
  }

  if (!all(alpha < 1 - x$beta)) {
    stop("alpha must be NULL or a numeric vector with values strictly between 0 and 1 - x$beta")
  }

  # For test.type 4, 6, or 8, save Futility (and Harm) columns
  if (x$test.type %in% c(4, 6)) {
    # save futility column for later
    fut_col <- out$Futility
    out <- out[, 1:3]
  } else if (x$test.type == 8) {
    # save harm and futility columns for later
    harm_col <- out$Harm
    fut_col <- out$Futility
    out <- out[, c("Analysis", "Value", "Efficacy")]
  }

  # Format for efficacy column names based on test.type
  efficacy_format <- "\u03b1=%s" # Simplified format

  # Rename efficacy column with alpha label
  names(out)[names(out) == "Efficacy"] <- sprintf(efficacy_format, x$alpha)

  # Get delta values for labels
  delta <- c(x$delta0, x$delta1)

  # If "~HR at bound" is in row names, we need to specify "HR" as deltaname and logdelta = TRUE
  # Also fix delta value for label that we need for P(Cross) rows
  if (is.null(deltaname) && any(grepl("~HR at bound", out$Value))) {
    deltaname <- "HR"
    logdelta <- TRUE
    delta <- exp(delta)
  }

  # Set rows for H0 boundary crossing probabilities
  h0Rows <- (out$Value == paste("P(Cross) if ", deltaname, "=", round(delta[1], ddigits), sep = ""))
  # Set rows for H1 boundary crossing probabilities
  h1Rows <- (out$Value == paste("P(Cross) if ", deltaname, "=", round(delta[2], ddigits), sep = ""))
  # Set rows for CP, CP H1, PP
  CPRows <- (out$Value == "CP")
  CPH1Rows <- (out$Value == "CP H1")
  PPRows <- (out$Value == "PP")

  # Initialize number of alpha columns
  n_alpha <- 1
  # Process each alpha level
  for (a in alpha) {
    if (isTRUE(all.equal(a, x$alpha, tolerance = 1e-7))) next # Skip if it's the original alpha
    n_alpha <- n_alpha + 1 # increment # of alpha columns

    # Create design with new alpha and the original efficacy testing schedule
    y <- gsAlternateAlphaDesign(x = x, alpha = a, r = r)
    # Retain recovered or explicitly supplied HR metadata at alternate alpha.
    y$hr0 <- x$hr0
    y$hr <- x$hr

    # Get summary for design with new alpha
    yout <- gsBoundSummary0(
      y, deltaname, logdelta, Nname, digits, ddigits, tdigits, timename,
      # POS is only computed for original alpha level
      exclude = exclude, POS = FALSE, ratio = ratio, r = r, prior = prior
    )
    # POS annotations can require extra rows only in the original table.
    # Match statistical rows within analyses instead of recycling columns.
    row_match <- match(paste(analysis_i, out$Value),
                       paste(attr(yout, "analysis_i"), yout$Value))
    out <- cbind(out, yout$Efficacy[row_match])
    names(out)[ncol(out)] <- sprintf(efficacy_format, a)

    # now if test.type is not 1, we need to add futility bounds
    # from original and recompute conditional power, and boundary crossing probabilities
    if (x$test.type > 1) {
      y2 <- x
      y2$upper$bound <- y$upper$bound
      y2$lower$bound <- pmin(x$lower$bound, y$upper$bound)
      if (x$test.type == 8 && !is.null(y2$harm)) {
        both_active <- y2$testLower & y2$testHarm
        y2$harm$bound[both_active] <- pmin(
          y2$harm$bound[both_active],
          y2$lower$bound[both_active]
        )
      }
      y2 <- gsDProb(theta = x$theta, d = y2)

      # We only need to fix rows for CP, CP H1, PP, and P(Cross), if test.type is not 1;
      # This uses futility bound from original alpha level

      # Fix probability of crossing under H0, if included
      if (!all(!h0Rows)) out[h0Rows, n_alpha + 2] <- round(cumsum(y2$upper$prob[, 1]), digits)
      # Fix probability of crossing under H1, if included
      if (!all(!h1Rows)) out[h1Rows, n_alpha + 2] <- round(cumsum(y2$upper$prob[, 2]), digits)
      # Fix CP, if included
      if (!all(!CPRows)) out[CPRows, n_alpha + 2] <- round(gsBoundCP(y2, r = r, theta = "thetahat")[, 2], digits)
      # Fix CP H1, if included
      if (!all(!CPH1Rows)) out[CPH1Rows, n_alpha + 2] <- round(gsBoundCP(y2, theta = x$delta, r = r)[, 2], digits)
      # Fix PP, if included
      if (!all(!PPRows)) {
        PP <- rep(0, x$k - 1)
        for (i in 1:(x$k - 1)) {
          PP[i] <- gsPP(y2, i = i, zi = y$upper$bound[i], theta = prior$z, wgts = prior$wgts, r = r, total = TRUE)
        }
        out[PPRows, n_alpha + 2] <- round(PP, digits)
      }
    }
  }

  # Reapply the original efficacy schedule after alternate alpha probability
  # rows are recomputed so no characteristic is reintroduced at a skipped look.
  inactive_upper <- which(gsBoundDisplayInactive(x$upper, x$testUpper))
  if (length(inactive_upper) > 0) {
    out[analysis_i %in% inactive_upper, 3:ncol(out)] <- NA
  }

  # Add futility (and harm) columns back
  if (x$test.type %in% c(4, 6)) {
    out <- cbind(out, fut_col)
    names(out)[ncol(out)] <- "Futility"
  } else if (x$test.type == 8) {
    out <- cbind(out, fut_col, harm_col)
    names(out)[(ncol(out) - 1):ncol(out)] <- c("Futility", "Harm")
  }

  class(out) <- c("gsBoundSummary", "data.frame")
  attr(out, "footnote") <- footnote
  return(out)
}

# gsAlternateAlphaDesign: non-binding efficacy bounds at alternate alpha ----
gsAlternateAlphaDesign <- function(
    x, alpha, r,
    sfu = x$upper$sf,
    sfupar = x$upper$param,
    usTime = x$upper$sTime) {
  if (x$k == 1) {
    y <- x
    y$alpha <- alpha
    y$upper$spend <- alpha
    y$upper$bound <- stats::qnorm(1 - alpha)
    y$upper$prob <- matrix(
      stats::pnorm(
        outer(sqrt(y$n.I), y$theta) - y$upper$bound
      ),
      nrow = 1
    )
    y$beta <- 1 - y$upper$prob[1, length(y$theta)]
    return(y)
  }

  test_upper <- if (is.null(x$testUpper)) rep(TRUE, x$k) else x$testUpper
  lower_sf <- if (is.null(x$lower) || is.null(x$lower$sf)) sfHSD else x$lower$sf
  lower_param <- if (is.null(x$lower) || is.null(x$lower$param)) -2 else x$lower$param
  lower_time <- if (is.null(x$lower)) NULL else x$lower$sTime

  # A type 4 helper gives the same non-binding efficacy calculation as type 1
  # while allowing the original selective efficacy schedule to be retained.
  gsDesign(
    k = x$k,
    n.I = x$n.I,
    maxn.IPlan = max(x$n.I),
    test.type = 4,
    alpha = alpha,
    beta = x$beta,
    timing = x$timing,
    sfu = sfu,
    sfupar = sfupar,
    sfl = lower_sf,
    sflpar = lower_param,
    endpoint = x$endpoint,
    delta = x$delta,
    delta1 = x$delta1,
    delta0 = x$delta0,
    r = r,
    usTime = usTime,
    lsTime = lower_time,
    testUpper = test_upper,
    testLower = TRUE
  )
}

# xprint roxy [sinew] ----
#' @export
#' @rdname gsBoundSummary
# xprint function [sinew] ----
xprint <- function(x, include.rownames = FALSE,
                   hline.after = c(-1, which(x$Value == x[1, ]$Value) - 1, nrow(x)),
                   add.to.row = NULL, ...) {
  footnote <- attr(x, "footnote")
  if (!is.null(footnote)) {
    columns <- ncol(x) + as.integer(include.rownames)
    html <- identical(list(...)$type, "html")
    note <- if (html) {
      sprintf('<tr><td colspan="%d">%s</td></tr>\n', columns, footnote)
    } else {
      sprintf("\\multicolumn{%d}{l}{\\parbox{0.95\\linewidth}{\\footnotesize %s}} \\\\\n", columns, footnote)
    }
    if (is.null(add.to.row)) add.to.row <- list(pos = list(), command = character())
    add.to.row$pos <- c(add.to.row$pos, list(nrow(x)))
    add.to.row$command <- c(add.to.row$command, note)
  }
  xtable::print.xtable(x, hline.after = hline.after, include.rownames = include.rownames, add.to.row = add.to.row, ...)
}

# print.gsBoundSummary roxy [sinew] ----
#' @export
#' @rdname gsBoundSummary
# print.gsBoundSummary function [sinew] ----
print.gsBoundSummary <- function(x, row.names = FALSE, digits = 4, ...) {
  if (any(x$Value == "")) {
    display <- format.data.frame(x, digits = digits)
    display[x$Value == "", setdiff(names(x), "Analysis")] <- ""
    print.data.frame(display, row.names = row.names, ...)
  } else {
    print.data.frame(x, row.names = row.names, digits = digits, ...)
  }
  footnote <- attr(x, "footnote")
  if (!is.null(footnote)) cat("\n", paste(strwrap(footnote), collapse = "\n"), "\n", sep = "")
  invisible(x)
}

# gsLegendText function [sinew] ----
gsLegendText <- function(test.type) {
  switch(as.character(test.type),
    "1" = expression(paste("Reject ", H[0])),
    "2" = c(expression(paste("Reject ", H[0])), "Continue", expression(paste("Reject ", H[0]))),
    "3" = c(expression(paste("Reject ", H[0])), "Continue", expression(paste("Reject ", H[1]))),
    "7" = c(expression(paste("Reject ", H[0])), "Continue", "Futility", "Harm"),
    "8" = c(expression(paste("Reject ", H[0])), "Continue", "Futility", "Harm"),
    c(expression(paste("Reject ", H[0])), "Continue", expression(paste("Reject ", H[1])))
  )
}

# sfprint function [sinew] ----
sfprint <- function(x) {
  # print spending function information
  if (x$name == "OF") {
    cat("O'Brien-Fleming boundary")
  } else if (x$name == "Pocock") {
    cat("Pocock boundary")
  } else if (x$name == "WT") {
    cat("Wang-Tsiatis boundary with Delta =", x$param)
  } else if (x$name == "Truncated") {
    cat(x$param$name, " spending function compressed to ", x$param$trange[1], ", ", x$param$trange[2], sep = "")
    if (!is.null(x$param$parname)) {
      cat(" with", x$param$parname, "=", x$param$param)
    }
  } else if (x$name == "Trimmed") {
    cat(x$param$name, " spending function trimmed at ", x$param$trange[1], ", ", x$param$trange[2], sep = "")
    if (!is.null(x$param$parname)) {
      cat(" with", x$param$parname, "=", x$param$param)
    }
  } else {
    cat(x$name, "spending function")
    if (!is.null(x$parname) && !is.null(x$param)) {
      cat(" with", x$parname, "=", x$param)
    }
  }
  cat("\n")
}

# summary.spendfn roxy [sinew] ----
#' @export
#' @rdname spendingFunction
#' @aliases summary.spendfn
# summary.spendfn function [sinew] ----
summary.spendfn <- function(object, ...) {
  # print spending function information
  if (object$name == "OF") {
    s <- "O'Brien-Fleming boundary"
  } else if (object$name == "Pocock") {
    s <- "Pocock boundary"
  } else if (object$name == "WT") {
    s <- paste("Wang-Tsiatis boundary with Delta =", object$param)
  } else if (object$name == "Truncated") {
    s <- paste(object$param$name, " spending function compressed to ", object$param$trange[1], ", ", object$param$trange[2], sep = "")
    if (!is.null(object$param$parname)) {
      s <- paste(s, " with", paste(object$param$parname, collapse = " "), "=", paste(object$param$param, collapse = " "))
    }
  } else if (object$name == "Trimmed") {
    s <- paste(object$param$name, " spending function trimmed at ", object$param$trange[1], ", ", object$param$trange[2], sep = "")
    if (!is.null(object$param$parname)) {
      s <- paste(s, " with", paste(object$param$parname, collapse = " "), "=", paste(object$param$param, collapse = " "))
    }
  } else if (object$name == "Gapped") {
    s <- paste(object$param$name, " spending function no spending in ", object$param$trange[1], ", ", object$param$trange[2], sep = "")
    if (!is.null(object$param$parname)) {
      s <- paste(s, " with", paste(object$param$parname, collapse = " "), "=", paste(object$param$param, collapse = " "))
    }
  } else if (object$name == "Lan-DeMets O'Brien-Fleming approximation") {
    if (object$parname == "none") {
      s <- "Lan-DeMets O'Brien-Fleming approximation spending function (no parameters)"
    } else {
      s <- paste(s, "with", paste(object$parname, collapse = " "), "=", paste(object$param, collapse = " "))
    }
  } else {
    s <- paste(object$name, "spending function")
    if (!is.null(object$parname) && !is.null(object$param)) {
      # Use %s for the numeric object$param in order to preserve the decimal
      # places entered by the user
      params <- sprintf("%s = %s", object$parname, round(object$param, digits = 5))
      params <- paste(params, collapse = ", ")
      s <- paste(s, "with", params)
    }
  }
  return(s)
}
