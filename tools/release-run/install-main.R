# Install pipdata's main branch (PROD) and the exact versions of the other
# PIP packages that main asks for, into a library of their own.
#
# From the pipsystem root:
#   Rscript --vanilla tools/release-run/install-main.R
#
# Why a separate library: the registered checkouts sit on development
# branches. This library holds what a teammate gets from GitHub today, and
# leaves the development library untouched.

source("tools/release-run/main-library.R")

dir.create(main_library, recursive = TRUE, showWarnings = FALSE)
use_main_library()

# pipaux looks up folders on the pipeline drive while it is being built, so
# the drive must be connected and PIP_ROOT_DIR set during the install.
source("experiments/one-survey/local-root.R")
Sys.setenv(PIP_ROOT_DIR = dirname(read_pip_main(".")))

# The versions main asks for are written in pipdata's own DESCRIPTION.
pipdata_checkout <- path.expand("~/Developer/pip/pipdata")
system2("git", c("-C", shQuote(pipdata_checkout), "fetch", "--quiet", "origin"))
description <- system2(
  "git",
  c("-C", shQuote(pipdata_checkout), "show", "origin/PROD:DESCRIPTION"),
  stdout = TRUE
)
description_file <- tempfile()
writeLines(description, description_file)

remotes_field <- read.dcf(description_file, fields = "Remotes")[1L, 1L]
references    <- trimws(strsplit(remotes_field, ",")[[1L]])
references    <- sub("^github::", "", references)
names(references) <- tolower(sub("@.*$", "", basename(references)))

# Dependencies first, pipdata last.
install_order <- c("stamp", "pipfun", "pipload", "wbpip", "dlw", "pipaux")
stopifnot(all(install_order %in% names(references)))
references <- c(references[install_order], pipdata = "PIP-Technical-Team/pipdata@PROD")

# Overrides: a version other than the one pipdata's main asks for, each with
# its reason. Remove a line once main asks for that version itself.
overrides <- c(
  # pipfun PROD after pull request 28 was merged (pipfun 1.0.2): finds the
  # pipeline folder when the package loads, and makes new_pip_release()
  # register the release only. pipdata main still pins an older commit.
  pipfun = "PIP-Technical-Team/pipfun@a5b8ca60d180921a373080f6a1da0299ebc2629f",
  # stamp branch run/release-20261207-test: stamp's ready_cran branch plus
  # two fixes that each have their own branch. (1) For a network share
  # mounted on macOS: save without a lock where files cannot be locked, and
  # retry the snapshot folder move. (2) A saved file is identified by its
  # place inside its store, not by its full address, so files saved from
  # Windows or under another mount name are found.
  stamp = "randrescastaneda/stamp@f25aa9db28d8e8cc2e247e6c178ea65872865624",
  # pipaux branch run/release-20261207-test: main plus three fixes that each
  # have their own branch: the duplicate-key check works when pipaux is run
  # from a script; PFW keeps its own region codes; GDM finds its inventory
  # file without a fixed Y: drive.
  pipaux = "PIP-Technical-Team/pipaux@aa712fbc13414ae3f97bf3cf18e7f9e638bdf0e4",
  # pipdata branch feat/process-what-we-have: main plus pull request 46 (a
  # real validation run can save its report) plus the plan "Process what we
  # have": the release name comes from pipfun; the processing function
  # registers its own stores, works with the surveys validated now and with
  # the newest version of each survey and module, takes a country choice,
  # has a completeness report against PFW, matches a file saved from this
  # machine to a store row that was written from Windows, loads haven
  # before it reads a survey file, and checks for missing welfare values
  # after the step that drops the rows without welfare (decision D6).
  pipdata = "PIP-Technical-Team/pipdata@13d264ac13c6790ef891f0ff40a83fd2e35cace2",
  # dlw branch fix/inventory-filename-case: master plus one fix. A file is
  # found by its name whatever its case; without it pipdata's download call,
  # which names the exact file, finds nothing.
  dlw = "worldbank/dlw@5315636f9a09d823af03f8a9a81f24d684071598"
)
references[names(overrides)] <- overrides

Sys.setenv(GITHUB_PAT = system2("gh", c("auth", "token"), stdout = TRUE))

# Optional: package names on the command line install only those.
wanted <- commandArgs(trailingOnly = TRUE)
if (length(wanted)) {
  stopifnot(all(wanted %in% names(references)))
  references <- references[wanted]
}

for (reference in references) {
  message("Installing ", reference)
  remotes::install_github(
    reference,
    lib          = main_library,
    dependencies = FALSE,
    upgrade      = "never",
    force        = TRUE,
    quiet        = TRUE
  )
}

# Receipt: what is installed, and from which commit.
for (package in names(references)) {
  installed <- utils::packageDescription(package, lib.loc = main_library)
  message(sprintf(
    "%-8s %-12s %s",
    package,
    installed$Version,
    installed$RemoteSha
  ))
}
