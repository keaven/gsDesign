# Whether to run exhaustive checks: R CMD check skips them unless NOT_CRAN is
# "true", as for the snapshot tests and vignettes
not_cran <- !nzchar(Sys.getenv("_R_CHECK_PACKAGE_NAME_")) ||
  identical(Sys.getenv("NOT_CRAN"), "true")

# Whether to run the full stress tests
run_full_stress_tests <- identical(
  tolower(Sys.getenv("GSDESIGN_RUN_STRESS_TESTS")),
  "true"
)

# Whether evaluating expr emits no output, messages, or warnings
is_silent <- function(expr) {
  noisy <- FALSE
  muffle <- function(restart) {
    function(cnd) {
      noisy <<- TRUE
      invokeRestart(restart)
    }
  }
  out <- capture.output(invisible(withCallingHandlers(
    expr,
    message = muffle("muffleMessage"),
    warning = muffle("muffleWarning")
  )))
  !noisy && length(out) == 0
}

# Like has_error() and has_warning(), but for a condition inheriting from
# `class`, optionally with a message containing `message`. A matching warning
# or message is muffled, so the evaluation of expr continues.
has_condition <- function(expr, class, message = NULL, fixed = TRUE) {
  cnd <- NULL
  tryCatch(
    withCallingHandlers(expr, condition = function(c) {
      if (!inherits(c, class)) {
        return()
      }
      if (is.null(cnd)) {
        cnd <<- c
      }
      if (inherits(c, "warning")) {
        invokeRestart("muffleWarning")
      }
      if (inherits(c, "message")) invokeRestart("muffleMessage")
    }),
    error = function(e) NULL
  )
  !is.null(cnd) &&
    (is.null(message) || grepl(message, conditionMessage(cnd), fixed = fixed))
}

# Replace functions in the namespace of a package (or where that namespace
# finds them, e.g., its imports or base), to count calls or inject failures.
# Returns a function restoring the originals, so use
# `restore <- mock(...); on.exit(restore(), add = TRUE)`.
mock <- function(..., .package = "gsDesign") {
  fns <- list(...)
  envs <- lapply(names(fns), function(name) {
    env <- asNamespace(.package)
    while (!exists(name, envir = env, inherits = FALSE)) {
      env <- parent.env(env)
    }
    env
  })
  set <- function(values) {
    for (i in seq_along(values)) {
      name <- names(fns)[i]
      unlockBinding(name, envs[[i]])
      assign(name, values[[i]], envir = envs[[i]])
      lockBinding(name, envs[[i]])
    }
  }
  old <- Map(get, names(fns), envs)
  set(fns)
  function() set(old)
}
