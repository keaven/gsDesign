# Compare a plot with its SVG snapshot `svg/<name>.svg`.
#
# `code` draws a base graphics plot or returns a ggplot. It is drawn with
# svglite using the Liberation fonts (as vdiffr does), so that text metrics,
# and therefore the SVG, do not depend on the fonts installed on the system.
# Creating a snapshot requires `--update`. A changed snapshot fails the
# comparison and is overwritten if tracked by Git, so that `git diff` shows
# the change. Running the tests with `--update` accepts all changes.
#
# Returns TRUE or a string describing the failure, for use as
# `(svg_snapshot(name, code))` in assert(). Comparisons are skipped on R
# < 4.5.3, which positioned plotmath subscripts differently.
svg_snapshot <- function(name, code, width = 10, height = 8) {
  if (
    getRversion() < "4.5.3" ||
      !requireNamespace("svglite", quietly = TRUE) ||
      !requireNamespace("fontLiberation", quietly = TRUE)
  ) {
    return(TRUE)
  }
  tmp <- tempfile(fileext = ".svg")
  on.exit(unlink(tmp), add = TRUE)
  svglite::svglite(
    tmp,
    width = width,
    height = height,
    user_fonts = liberation_fonts()
  )
  dev <- grDevices::dev.cur()
  tryCatch(
    capture.output({
      p <- code
      if (inherits(p, "ggplot")) print(p)
    }),
    finally = grDevices::dev.off(dev)
  )
  # svglite writes nonzero numbers below 1 with enough digits to show them, so
  # write coordinates that round to zero (e.g., floating-point noise) as 0.00
  svg <- readLines(tmp)
  attrs <- gregexpr("'[^']*'", svg)
  regmatches(svg, attrs) <- lapply(
    regmatches(svg, attrs),
    gsub,
    pattern = "(?<![0-9.])-?0[.]00[0-9]*",
    replacement = "0.00",
    perl = TRUE
  )
  path <- file.path("svg", paste0(name, ".svg"))
  compare_svg(svg, path, update = "--update" %in% commandArgs(TRUE))
}

compare_svg <- function(svg, path, update) {
  new <- !file.exists(path)
  if (new && !update) {
    return(sprintf(
      "Missing SVG snapshot %s. Run with --update to create it.",
      path
    ))
  }
  if (!new && identical(svg, readLines(path))) {
    return(TRUE)
  }
  tracked <- !new &&
    system2(
      "git",
      c("ls-files", "--error-unmatch", shQuote(path)),
      stdout = FALSE,
      stderr = FALSE
    ) ==
      0
  if (update || tracked) {
    dir.create(dirname(path), showWarnings = FALSE, recursive = TRUE)
    writeLines(svg, path)
  }
  if (update) {
    return(TRUE)
  }
  sprintf(
    "SVG snapshot %s changed%s",
    path,
    if (tracked) "; review it with `git diff`" else ""
  )
}

# Liberation fonts for all font families and faces
liberation_fonts <- function() {
  font <- function(family, face) {
    list(
      alias = paste("Liberation", family),
      file = system.file(
        "fonts",
        "liberation-fonts",
        sprintf("Liberation%s-%s.ttf", family, face),
        package = "fontLiberation"
      )
    )
  }
  faces <- function(family) {
    list(
      plain = font(family, "Regular"),
      bold = font(family, "Bold"),
      italic = font(family, "Italic"),
      bolditalic = font(family, "BoldItalic"),
      symbol = font("Sans", "Regular")
    )
  }
  list(
    sans = faces("Sans"),
    serif = faces("Serif"),
    mono = faces("Mono"),
    symbol = faces("Sans")
  )
}

# Print an RTF file. r2rtf before 1.4.0 wrote the typo `\ffroman` in the font table
cat_rtf <- function(path) {
  cat(
    sub("\\ffroman", "\\froman", readLines(path), fixed = TRUE),
    sep = "\n"
  )
}
