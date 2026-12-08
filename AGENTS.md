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

- Run focused
  [`testthat::test_file()`](https://testthat.r-lib.org/reference/test_file.html)
  checks for touched areas before broad tests.
- Before release-style commits, run:

``` r

pkgload::load_all(".")
testthat::test_dir("tests/testthat")
```

- Full test runs may delete RTF snapshots under
  `tests/testthat/_snaps/independent-test-as_rtf/`. Restore unintended
  snapshot deletions before committing.
- Tests use the testthat 3rd edition. Name `tolerance =` explicitly; it
  is a relative tolerance, so compare small probabilities with absolute
  checks.
- Keep CRAN check time low: use `expect_plot_snapshot()` (from
  `tests/testthat/helper-vdiffr.R`) for plot snapshots, and add
  `skip_on_cran()` to exhaustive or long-running tests when a faster
  test covers the same code on CRAN.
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
