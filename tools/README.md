# tools/

Build helpers for the pkgdown site. They are not part of the R package
(`docs/`, `pkgdown/` and `docs-dev/` are listed in `.Rbuildignore`), but
they do live in this directory so the site fixes are reproducible.

## `fix-site.R` — post-build site fixes

Run from the package root after every `pkgdown::build_site()`:

```sh
Rscript tools/fix-site.R
```

The site has two trees: `docs/` is the CRAN release and `docs/dev/` is
the development version (pkgdown `development: mode: auto`). The script
fixes both, giving the `/dev/` tree canonicals and sitemap URLs under
`/dev/`.

It performs five fixes that pkgdown 2.x cannot do on its own:

1. **Removes rendered admin pages.** pkgdown renders every `*.md` file
   in the package root and in `.github/` as a documentation page, so
   `AGENTS.md` shows up as `docs/AGENTS.html` (and as a `docs/AGENTS.md`
   copy for the LLM index). `AGENTS.md` has to stay at the repo root for
   agent tooling, and moving it to `.github/` does not help because
   pkgdown renders `.github/*.md` as well, so the script deletes the
   stale output. `AGENTS.*`, `TODO.*`, `CLAUDE.*`, `GEMINI.*`,
   `ISSUE_TEMPLATE.*` and `docs-dev.*` are removed from both trees.
   (`ISSUE_TEMPLATE.md` is no longer in the package root; it lives in
   `.github/ISSUE_TEMPLATE/` as issue forms.) `_redirects` 404s the same
   paths, for the root and for `/dev/`.
2. **Publishes README images.** pkgdown only copies images from
   `man/figures` and `vignettes/figures`, but `README.Rmd` knits its
   figures into `tools/`, so the home page would carry `<img>` URLs that
   404. The script copies the files the rendered home page references.
3. **Adds canonical links.** Every `docs/**/*.html` page gets exactly one
   `<link rel="canonical" href="https://rfm.rsquaredacademy.com/<path>">`
   tag (`index.html` points at `/`, the development index at `/dev/`).
   pkgdown's redirect stubs (alias pages with a `<meta
   http-equiv="refresh">` and `noindex`) get a canonical pointing at the
   page they redirect to; the Search Console verification file
   `google*.html` is skipped. pkgdown has no built-in canonical option,
   and the alternative — a `template: includes: in_header` snippet —
   would have to inject the tag with JavaScript, which crawlers are not
   required to run. A static tag written into the files is the reliable
   option, so the site is built and then patched.
4. **Cleans `sitemap.xml`.** pkgdown builds the sitemap from every
   `*.html` file in the tree, which includes `404.html`, the Google
   verification file, and admin pages such as `AGENTS.html`,
   `ISSUE_TEMPLATE.html` and `CONDUCT.html`. The script rewrites both
   sitemaps so they list only reader-facing pages that actually exist.
5. **Labels the development tree.** pkgdown marks `/dev/` only with a red
   version number and an "In-development version" tooltip; the script
   adds a visible "development version" badge next to the version in the
   `/dev/` navbar.

The script is idempotent and exits with an error if a page does not end
up with exactly one canonical link.

## Order of operations

```sh
Rscript -e 'pkgdown::build_site()'
Rscript tools/fix-site.R
```

The release tree (`docs/` root) is built from `origin/master` so that
the main URL keeps showing the CRAN release: extract `git archive
origin/master` to a temporary directory, add
`development: mode: release` to `_pkgdown.yml`, run `build_site()`
there, copy the result over `docs/` (keeping `CNAME`, `_headers`,
`_redirects` and the Search Console file), then run the script above.

Afterwards commit `docs/` together with the source changes.
