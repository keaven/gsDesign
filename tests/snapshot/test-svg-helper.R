assert("creating an SVG baseline requires an explicit update", {
  path <- tempfile(fileext = ".svg")
  on.exit(unlink(path), add = TRUE)
  svg <- "<svg/>"
  result <- compare_svg(svg, path, update = FALSE)
  (has_match(result, I("--update")))
  (!file.exists(path))
  (compare_svg(svg, path, update = TRUE))
  (readLines(path) %==% svg)
  (compare_svg(svg, path, update = FALSE))
})
