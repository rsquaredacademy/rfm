#!/usr/bin/env Rscript
# Post-build fixes for the rfm pkgdown site.
#
# pkgdown 2.x has no option to emit <link rel="canonical"> tags and its
# sitemap is built from every *.html file that happens to sit in docs/,
# so it picks up 404.html, the Search Console verification file and any
# admin page pkgdown renders from a root *.md file. This script closes
# those gaps after `pkgdown::build_site()`:
#
#   1. deletes stale admin pages that should not be part of the site
#      (AGENTS.*, TODO.*, CLAUDE.*, GEMINI.*, ISSUE_TEMPLATE.*);
#   2. copies README images that pkgdown does not publish (it only
#      copies man/figures and vignettes/figures, but README.Rmd knits
#      its figures into tools/);
#   3. inserts exactly one self-referencing canonical link into every
#      docs/**/*.html page (index.html -> site root "/");
#   4. rewrites sitemap.xml so it only lists reader-facing pages that
#      really exist, dropping 404.html, google*.html, AGENTS.html,
#      ISSUE_TEMPLATE.html and CONDUCT.html;
#   5. labels the /dev/ build as the development version in the navbar.
#
# The site has two trees: docs/ is the CRAN release and docs/dev/ is the
# development version (pkgdown `development: mode: auto`). Both get the
# same treatment, with canonicals and sitemap URLs under /dev/ for the
# development tree.
#
# It is idempotent: running it twice produces the same output.
#
# Usage (from the package root, after pkgdown::build_site()):
#
#   Rscript tools/fix-site.R
#
# See tools/README.md for why this is a post-build step and not an
# in_header template include.

site_url <- "https://rfm.rsquaredacademy.com"
docs_dir <- "docs"

if (!dir.exists(docs_dir)) {
  stop("docs/ not found; run pkgdown::build_site() first", call. = FALSE)
}

# the release tree plus the development tree, when pkgdown wrote one
site_dirs <- c(docs_dir, file.path(docs_dir, "dev"))
site_dirs <- site_dirs[dir.exists(site_dirs)]

# -- helpers -----------------------------------------------------------

# admin pages pkgdown renders from repo-root *.md files, and leftovers
# from older builds
stale_names <- c(
  "AGENTS.html", "AGENTS.md",
  "TODO.html", "TODO.md",
  "CLAUDE.html", "CLAUDE.md",
  "GEMINI.html", "GEMINI.md",
  "ISSUE_TEMPLATE.html", "ISSUE_TEMPLATE.md",
  "docs-dev.html", "docs-dev.md"
)

# HTML pages of one tree, excluding the /dev/ tree when scanning the root
site_html <- function(site_dir) {
  files <- list.files(
    site_dir,
    pattern = "\\.html$",
    recursive = TRUE,
    full.names = TRUE
  )
  files <- gsub("\\\\", "/", files)
  if (identical(site_dir, docs_dir)) {
    files <- files[!grepl(paste0("^", docs_dir, "/dev/"), files)]
  }
  files
}

# https://rfm.rsquaredacademy.com/<path>, with directory URLs for indexes
canonical_for <- function(path) {
  rel <- sub(paste0("^", docs_dir, "/"), "", gsub("\\\\", "/", path))
  if (rel == "index.html") {
    paste0(site_url, "/")
  } else if (rel == "dev/index.html") {
    paste0(site_url, "/dev/")
  } else {
    paste0(site_url, "/", rel)
  }
}

# The Search Console verification file is a bare text file, not a page.
skip_canonical <- function(path) {
  grepl("^google[0-9a-f]+\\.html$", basename(path), ignore.case = TRUE)
}

# pkgdown writes redirect stubs for function aliases (and other renamed
# topics): a page with <meta http-equiv="refresh"> and meta robots
# noindex that pkgdown also leaves out of the sitemap. For those the
# canonical URL is the redirect target, not the stub itself.
redirect_target <- function(lines) {
  hit <- grep('http-equiv="refresh"', lines, value = TRUE, fixed = TRUE)
  if (length(hit) == 0) {
    return(NULL)
  }
  url <- sub('.*URL=([^"]+)".*', "\\1", hit[1])
  if (identical(url, hit[1])) NULL else url
}

# -- 1. admin pages that must not be published -------------------------

# pkgdown renders every *.md file in the package root (and .github/),
# so e.g. AGENTS.md becomes docs/AGENTS.html on every build. AGENTS.md
# has to stay at the repo root for agent tooling, and moving it to
# .github/ does not help because pkgdown renders .github/*.md too, so
# the rendered output is removed here instead.
for (site_dir in site_dirs) {
  stale <- file.path(site_dir, stale_names)
  removed <- stale[file.exists(stale)]
  if (length(removed) > 0) {
    file.remove(removed)
    message(
      "Removed stale admin files from ", site_dir, ": ",
      paste(basename(removed), collapse = ", ")
    )
  }
}

# -- 2. README images --------------------------------------------------

# README.Rmd knits its figures into tools/README-*.png, but pkgdown
# only publishes images from man/figures and vignettes/figures, so the
# rendered home page carries <img> URLs that 404. Copy the referenced
# files from tools/ into the tree that references them.
fix_readme_images <- function(site_dir) {
  index <- file.path(site_dir, "index.html")
  if (!file.exists(index)) {
    return(invisible())
  }
  lines <- readLines(index, warn = FALSE, encoding = "bytes")
  srcs <- regmatches(lines, gregexpr('src="[^"]*"', lines))
  srcs <- unique(gsub('^src="|"$', "", unlist(srcs)))
  srcs <- srcs[!grepl("^(https?:)?//|^/|^data:|^#", srcs)]
  copied <- character()
  for (src in srcs) {
    dst <- file.path(site_dir, src)
    if (file.exists(dst)) {
      next
    }
    cand <- file.path("tools", basename(src))
    if (file.exists(cand)) {
      dir.create(dirname(dst), recursive = TRUE, showWarnings = FALSE)
      file.copy(cand, dst, overwrite = TRUE)
      copied <- c(copied, src)
    }
  }
  if (length(copied) > 0) {
    message(
      "Copied README images into ", site_dir, ": ",
      paste(copied, collapse = ", ")
    )
  }
  invisible()
}
for (site_dir in site_dirs) {
  fix_readme_images(site_dir)
}

# -- 3. canonical links ------------------------------------------------

for (site_dir in site_dirs) {
  html_files <- site_html(site_dir)
  html_files <- html_files[!skip_canonical(html_files)]

  added <- 0L
  stubs <- 0L
  for (path in html_files) {
    # encoding = "bytes": read/write the file verbatim even if it contains
    # characters that are not representable in the native locale (Windows)
    lines <- readLines(path, warn = FALSE, encoding = "bytes")
    # drop any canonical link we inserted on an earlier run
    lines <- lines[!grepl("rel=[\"']canonical[\"']", lines)]
    head_end <- grep("</head>", lines, ignore.case = TRUE)
    if (length(head_end) == 0) {
      warning("No </head> in ", path, "; skipped", call. = FALSE)
      next
    }
    target <- redirect_target(lines)
    href <- if (is.null(target)) canonical_for(path) else target
    if (!is.null(target)) {
      stubs <- stubs + 1L
    }
    tag <- sprintf('<link rel="canonical" href="%s">', href)
    lines <- append(lines, tag, after = head_end[1] - 1L)
    writeLines(lines, path, useBytes = TRUE)
    added <- added + 1L
  }
  message(
    "Inserted canonical links into ", added, " HTML pages in ", site_dir,
    " (", stubs, " redirect stubs point at their target)"
  )
}

# -- 4. sitemap.xml ----------------------------------------------------

# pages that are either not for readers or not real pages
excluded <- c(
  "404.html",
  "AGENTS.html",
  "TODO.html",
  "CLAUDE.html",
  "GEMINI.html",
  "ISSUE_TEMPLATE.html",
  "docs-dev.html",
  "CONDUCT.html"
)

for (site_dir in site_dirs) {
  sitemap_path <- file.path(site_dir, "sitemap.xml")
  if (!file.exists(sitemap_path)) {
    warning("No sitemap in ", site_dir, "; skipped", call. = FALSE)
    next
  }

  sitemap <- paste(readLines(sitemap_path, warn = FALSE), collapse = "\n")
  entries <- regmatches(
    sitemap,
    gregexpr("<url><loc>[^<]+</loc></url>", sitemap)
  )[[1]]

  locs <- sub("^<url><loc>", "", entries)
  locs <- sub("</loc></url>$", "", locs)
  rel <- sub(paste0("^", site_url, "/?"), "", locs)

  keep <- !(basename(rel) %in% excluded) &
    !grepl("^google[0-9a-f]+\\.html$", basename(rel), ignore.case = TRUE) &
    file.exists(file.path(docs_dir, rel))

  new_sitemap <- paste0(
    "<urlset xmlns = 'http://www.sitemaps.org/schemas/sitemap/0.9'>\n",
    paste0("<url><loc>", locs[keep], "</loc></url>\n", collapse = ""),
    "</urlset>\n"
  )
  writeLines(new_sitemap, sitemap_path, useBytes = TRUE)
  message(
    "Sitemap ", sitemap_path, ": kept ", sum(keep), " of ", length(locs),
    " URLs (", length(locs) - sum(keep), " dropped)"
  )
}

# -- 5. development version label --------------------------------------

# pkgdown marks the development build only with a red version number and
# an "In-development version" tooltip; add the words so readers landing
# on /dev/ from a search result can see what the page is.
dev_badge <- '<span class="badge text-bg-danger align-text-top">development version</span>'
for (site_dir in site_dirs) {
  if (!grepl("/dev$", site_dir)) {
    next
  }
  html_files <- site_html(site_dir)
  labelled <- 0L
  for (path in html_files) {
    lines <- readLines(path, warn = FALSE, encoding = "bytes")
    hit <- grep('class="nav-text text-danger me-auto"', lines, fixed = TRUE)
    # the tooltip already says "In-development version", so look for the
    # badge itself rather than the words
    hit <- hit[!grepl(dev_badge, lines[hit], fixed = TRUE)]
    if (length(hit) == 0) {
      next
    }
    lines[hit] <- sub(
      "</small>",
      paste0(" ", dev_badge, "</small>"),
      lines[hit],
      fixed = TRUE
    )
    writeLines(lines, path, useBytes = TRUE)
    labelled <- labelled + 1L
  }
  message("Labelled ", labelled, " /dev/ pages as the development version")
}

# -- 6. sanity check ---------------------------------------------------

for (site_dir in site_dirs) {
  html_files <- site_html(site_dir)
  html_files <- html_files[!skip_canonical(html_files)]
  canonical_counts <- vapply(
    html_files,
    function(path) {
      sum(grepl(
        "<link rel=\"canonical\"",
        readLines(path, warn = FALSE, encoding = "bytes"),
        fixed = TRUE
      ))
    },
    integer(1)
  )
  if (any(canonical_counts != 1L)) {
    stop(
      "Expected exactly one canonical link per page in ", site_dir,
      "; problems: ",
      paste(names(canonical_counts)[canonical_counts != 1L], collapse = ", "),
      call. = FALSE
    )
  }
  message(
    "OK: one canonical link on each of ", length(canonical_counts),
    " pages in ", site_dir
  )
}
