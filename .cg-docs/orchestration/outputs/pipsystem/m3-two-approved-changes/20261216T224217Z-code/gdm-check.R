# Build gdm before and after the edit, in memory only. Prints counts only.
# Run from the pipsystem root.
release  <- "20261207"
identity <- "TEST"

source("tools/release-run/main-library.R")
source("experiments/one-survey/local-root.R")
pipeline_folder <- read_pip_main(".")
Sys.setenv(PIP_ROOT_DIR = dirname(pipeline_folder))
options(pipfun.main_dir = pipeline_folder)
token <- system2("gh", c("auth", "token"), stdout = TRUE)
Sys.setenv(GITHUB_PAT = token, GH_PASS = token)
use_main_library()
invisible(pipfun::setup_working_release(
  release = release, identity = identity,
  main_dir = pipeline_folder, verbose = FALSE
))
suppressMessages(library(data.table))

repo <- "/Users/acastanedaa/Developer/pip/pipaux"
codes <- list(
  before = system2("git", c("-C", repo, "show",
                            "aa712fbc13414ae3f97bf3cf18e7f9e638bdf0e4:R/aux_gdm.R"),
                   stdout = TRUE),
  after = readLines(file.path(repo, "R/aux_gdm.R"))
)

build <- function(lines) {
  env <- new.env(parent = asNamespace("pipaux"))
  # Keep a copy of the table just before the final column selection.
  at <- grep("# ---- Finalize table ----", lines, fixed = TRUE)
  stopifnot(length(at) == 1L)
  lines <- append(lines, "  .mid <<- data.table::copy(df)", after = at)
  env$.mid <- NULL
  eval(parse(text = lines), envir = env)
  # Nothing is saved: the save function returns the table instead.
  env$pip_aux_save <- function(x, ...) x
  final <- env$aux_gdm_update(
    branch = paste0(release, "_", identity), detail = FALSE
  )
  list(mid = env$.mid, final = data.table::copy(final))
}

res <- lapply(codes, build)

excepted <- c("CHN", "IDN", "IND")
for (v in names(res)) {
  cat("\n== ", v, ": rows by survey_coverage (before column selection)\n", sep = "")
  print(res[[v]]$mid[country_code %in% excepted,
                     .N, keyby = .(country_code, survey_coverage)])
}

a <- res$before$mid
b <- res$after$mid
others <- setdiff(names(a), "survey_coverage")
cat("\nRows before/after:", nrow(a), nrow(b), "\n")
cat("All other columns identical:",
    isTRUE(all.equal(a[, ..others], b[, ..others], check.attributes = FALSE)),
    "\n")
changed <- a$survey_coverage != b$survey_coverage
cat("Rows with changed survey_coverage:", sum(changed, na.rm = TRUE),
    "- countries:", toString(sort(unique(a$country_code[changed]))), "\n")

cat("\nFinal gdm rows before/after:",
    nrow(res$before$final), nrow(res$after$final), "\n")
cat("Final gdm has a survey_coverage column:",
    "survey_coverage" %in% names(res$after$final), "\n")
cat("Final gdm identical before and after:",
    isTRUE(all.equal(res$before$final, res$after$final,
                     check.attributes = FALSE)), "\n")
