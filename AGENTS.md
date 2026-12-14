# AGENTS.md

Use these instructions when working in the `keaven/gsDesign` R package.

## Repository workflow

- Check `git status --short --branch` before edits, staging, committing,
  or pulling.
- Preserve unrelated user changes. Do not revert generated or
  user-edited files unless asked.
- Prefer `rg` for code searches.
- When an issue branch starts with a number, infer the likely GitHub
  issue from that number, but verify exact issue metadata when needed.

## Version in DESCRIPTION file

- For development work after a release, bump `DESCRIPTION` to the next
  `.900x` version. Example: `3.9.1` becomes `3.9.1.9000`; if already
  `.9000`, increment to `.9001`.

## NEWS.md

- Add concise entries to the top `# gsDesign (development version)`
  section of `NEWS.md`.
- Use the existing headings such as `## Bug fixes`, `## Documentation`,
  and `## Testing`.
- Include the issue number when known, for example `(#264)`.

## Testing

- Tests use testit. `tests/test-all.R` runs `tests/testit/` and, except
  in `R CMD check` without `NOT_CRAN=true`, the snapshots in
  `tests/snapshot/`.
- From the package root, run focused tests for touched areas with a file
  name filter before broad tests, and run all tests before release-style
  commits. testit installs the package to a temporary library first, and
  the run stops if that fails.

``` sh
Rscript tests/test-all.R --filter=gsSurv
Rscript tests/test-all.R
```

- Write tests as `assert("fact", { ... })` with checks in
  statement-level `()`. Checks inside helper functions are not run
  unless the helper calls `assert()` itself. Use `%==%` for identical
  values and [`all.equal()`](https://rdrr.io/r/base/all.equal.html) for
  numbers; name `tolerance =` explicitly, a relative tolerance, so
  compare small probabilities with absolute checks. Use `has_error()`
  and `has_warning()` for conditions. For classed conditions, use
  `has_condition()` from `tests/testit/helper-utils.R` for errors and
  pass `type = "warning"` for warnings.
- Printed output snapshots are `tests/snapshot/test-*.md` files. Plot
  snapshots use `svg_snapshot()` (from `tests/snapshot/helper.R`) and
  are stored in `tests/snapshot/svg/`; they are compared on R \>= 4.5.3
  when svglite and fontLiberation are installed, and need svglite (\>=
  2.3.0), which formats rotated text differently. Test runs overwrite
  changed snapshots that are tracked by Git; review them with `git diff`
  and revert unexpected changes. A run fails if an SVG snapshot is
  missing or if it adds missing output to a Markdown snapshot. Pass
  `--update` to create missing snapshots or accept changes to untracked
  snapshots.
- Keep CRAN check time low: guard exhaustive or long-running tests with
  `if (not_cran) assert(...)` when a faster test covers the same code on
  CRAN.
- Each vignette with R code starts with the `cran-check` chunk, which
  skips evaluation when `R CMD check` re-builds vignettes without
  `NOT_CRAN=true`. Copy it into new vignettes. Run checks with
  `NOT_CRAN=true` to evaluate vignette code.
- Run `git diff --check` before staging or committing.
- When changing `DESCRIPTION`, verify:

``` r

pkgload::load_all(".")
as.character(utils::packageVersion("gsDesign"))
```

## pkgdown

- Rebuild local pkgdown with:

``` r

pkgdown::build_site()
```

- pkgdown writes to `docs/`, which is ignored in this checkout. Do not
  expect generated site files in `git status` unless ignore rules
  change.

## Commit and push

- Run `devtools::document()` before staging or committing changes to
  update documentation and NAMESPACE.
- Stage only intentional source, documentation, tests, NEWS, and version
  changes.
- Use concise issue-focused commit messages.
- Push the current branch explicitly with
  `git push origin <branch-name>`. Do not push to `main` directly.
