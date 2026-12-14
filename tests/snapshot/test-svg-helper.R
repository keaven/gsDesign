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

assert("a changed SVG snapshot fails and stays unless tracked or updated", {
  path <- tempfile(fileext = ".svg")
  on.exit(unlink(path), add = TRUE)
  writeLines("<svg/>", path)
  result <- compare_svg("<svg></svg>", path, update = FALSE)
  (has_match(result, I("changed")))
  (readLines(path) %==% "<svg/>")
  (compare_svg("<svg></svg>", path, update = TRUE))
  (readLines(path) %==% "<svg></svg>")
})
