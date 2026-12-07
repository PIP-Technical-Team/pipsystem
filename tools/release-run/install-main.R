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
  # pipfun pull request 28 (pipfun 1.0.2): finds the pipeline folder when the
  # package loads, and makes new_pip_release() register the release only.
  pipfun = "PIP-Technical-Team/pipfun@fe703b2ac39286db112b7273bd772426d70434ed",
  # stamp branch fix/lock-unsupported-filesystem: the version main asks for
  # plus two changes for a network share mounted on macOS: save without a
  # lock where files cannot be locked, and retry the snapshot folder move.
  stamp = "randrescastaneda/stamp@99dc1345565620359e74711c81f4ddb6aeb384a2",
  # pipaux branch fix/validate-is-uniq-namespace: main plus one change, so the
  # duplicate-key check works when pipaux is run from a script.
  pipaux = "PIP-Technical-Team/pipaux@a54ebfadd9f1604f73c724c2a85d503c42c8af72"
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
