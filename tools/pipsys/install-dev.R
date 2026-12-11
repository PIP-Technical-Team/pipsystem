# From the hub root: Rscript --vanilla tools/pipsys/install-dev.R [package ...]
# Default: pipdata and its registered hard dependencies, not every repository.
stopifnot(Sys.info()[["sysname"]] == "Darwin")
source("tools/pipsys/dev-library.R")
lib <- getOption("pipsystem.dev.library")
dir.create(lib, recursive = TRUE, showWarnings = FALSE, mode = "0700")
stopifnot(dir.exists(lib))
.libPaths(c(lib, .libPaths()))
Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep))
options(repos = c(CRAN = "https://cloud.r-project.org"))
registry <- read.csv("tools/pipsys/packages.csv")
registry <- subset(registry, package != "pipsystem")
paths <- setNames(path.expand(registry$mac_path), registry$package)
targets <- commandArgs(TRUE)
if (!length(targets)) targets <- "pipdata"
stopifnot(all(targets %in% names(paths)))
updated <- logical()
install_one <- function(pkg) {
  if (pkg %in% names(updated)) return(updated[[pkg]])
  git <- function(args, output = TRUE) {
    value <- system2("git", c("-C", shQuote(paths[[pkg]]), args), stdout = output)
    stopifnot(if (output) is.null(attr(value, "status")) else value == 0L)
    value
  }
  sha <- git("rev-parse HEAD")
  branch <- git("branch --show-current")
  stopifnot(length(branch) == 1L, nzchar(branch))
  archive <- tempfile(fileext = ".tar")
  src <- tempfile()
  dir.create(src)
  git(c("archive", "--format=tar", "-o", shQuote(archive), sha), FALSE)
  utils::untar(archive, exdir = src)
  description <- file.path(src, "DESCRIPTION")
  desc <- read.dcf(description)
  stopifnot(desc[1, "Package"] == pkg)
  fields <- intersect(c("Depends", "Imports", "LinkingTo"), colnames(desc))
  deps <- trimws(sub("\\s*\\(.*", "", unlist(strsplit(desc[1, fields], ","))))
  changed <- vapply(intersect(deps, names(paths)), install_one, logical(1))
  old <- suppressWarnings(utils::packageDescription(pkg, lib.loc = lib))
  rebuild <- !is.list(old) || !identical(old$PipsystemSHA, sha) || any(changed)
  if (rebuild) {
    # Registered dependencies already came from committed snapshots, not Remotes.
    if ("Remotes" %in% colnames(desc)) {
      refs <- trimws(strsplit(desc[1, "Remotes"], ",")[[1]])
      refs <- refs[!sub("@.*", "", basename(refs)) %in% names(paths)]
      desc <- desc[, colnames(desc) != "Remotes", drop = FALSE]
      if (length(refs)) desc <- cbind(desc, Remotes = paste(refs, collapse = ", "))
    }
    desc <- cbind(desc, PipsystemSHA = sha, PipsystemBranch = branch)
    write.dcf(desc, description)
    remotes::install_local(src, lib = lib, dependencies = NA, upgrade = "never",
                           build = FALSE, force = TRUE)
  }
  receipt <- utils::packageDescription(pkg, lib.loc = lib)
  stopifnot(identical(receipt$PipsystemSHA, sha))
  message(pkg, " ", receipt$Version, " ", branch, " ", sha)
  updated[[pkg]] <<- rebuild
  rebuild
}
invisible(lapply(targets, install_one))
