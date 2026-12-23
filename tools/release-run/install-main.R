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
pipdata_checkout <- path.expand("~/Developer/pip-backend-v2/pipdata")
pipster_checkout <- path.expand("~/Developer/pip-backend-v2/pipster")
stamp_checkout   <- path.expand("~/Developer/pub-Rpackages/stamp")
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
references <- c(
  references[install_order],
  # pipster calculates the survey estimates that pipdata saves (stage
  # `estimates`): mean, median, Gini, mean log deviation, polarization,
  # decile shares and poverty. pipdata main does not ask for it yet. Branch
  # feat/m3-survey-estimates (local commit).
  pipster = paste0(
    "local:", pipster_checkout, "@dfd83876025bff0bc140f147e59361e301e4ce0f"
  ),
  pipdata = "PIP-Technical-Team/pipdata@PROD"
)

# Overrides: a version other than the one pipdata's main asks for, each with
# its reason. Remove a line once main asks for that version itself.
overrides <- c(
  # pipfun PROD after pull request 28 was merged (pipfun 1.0.2): finds the
  # pipeline folder when the package loads, and makes new_pip_release()
  # register the release only. pipdata main still pins an older commit.
  pipfun = "PIP-Technical-Team/pipfun@a5b8ca60d180921a373080f6a1da0299ebc2629f",
  # stamp branch run/release-20261207-test: stamp's master (which now holds
  # the two earlier fixes: saving on a network share mounted on macOS, and
  # finding a file by its place inside its store) plus two fixes that each
  # have their own branch. (1) Pull request 25: a save that stopped half way
  # is saved again, so its version is recorded, and a failed save keeps its
  # reason. (2) The move of the snapshot folder is tried for about 47
  # seconds, not 2 (decision D8). M3 December 23, branch perf/batch-saves
  # (local commit): stamp accepts its own records from any address, a save
  # makes fewer trips to the network drive, and several processes can save at
  # the same time (st_batch_start()).
  stamp = paste0(
    "local:", stamp_checkout, "@748bec3fb19c7352479061b2d395cb6c1ca41364"
  ),
  # pipaux branch run/release-20261207-test: main plus three fixes that each
  # have their own branch: the duplicate-key check works when pipaux is run
  # from a script; PFW keeps its own region codes; GDM finds its inventory
  # file without a fixed Y: drive. M3: branch fix/gdm-no-country-exception
  # adds one commit on top: the CHN/IDN/IND line in aux_gdm is removed.
  pipaux = "PIP-Technical-Team/pipaux@f07dc81a7c422f2fb6ee7119ef86340e225dabee",
  # pipdata branch feat/process-what-we-have: main plus pull request 46 (a
  # real validation run can save its report) plus the plan "Process what we
  # have": the release name comes from pipfun; the processing function
  # registers its own stores, works with the surveys validated now and with
  # the newest version of each survey and module, takes a country choice,
  # has a completeness report against PFW, matches a file saved from this
  # machine to a store row that was written from Windows, loads haven
  # before it reads a survey file, checks for missing welfare values after
  # the step that drops the rows without welfare (decision D6), keeps the
  # columns of the shared list at each checkpoint (D7), records a survey
  # that could not be saved and goes on with the others (D9), and can start
  # from the record of an earlier run (its planning left a search index on
  # the table that the run's safety check compares exactly), gives a survey
  # that is new to the shared list its welfare type, and reads the files the
  # metadata step needs with pipload's reader that takes a store and a
  # version, leaves the 2005 PPP round out of every survey's CPI and PPP
  # values (decision D11), and the price step reports the content hashes
  # that its own checkpoint checks (fault F28), and the clean fingerprints
  # leave out the file address (F25), and the new step that saves each
  # survey's mean (pd_survey_means(), stage `means`; plan "Finish the M2
  # walking skeleton", step 1), and the release record and its reader
  # (pd_release_record(), pd_release_read(), stage `record`; step 2), which
  # follows the release's PFW: welfare type, PFW surveys without a file, and
  # PFW checked against its release branch on GitHub. This commit must be
  # pushed before the install can find it.
  # M3 "save by purpose" (plan 2026-12-15): branch feat/m3-save-by-purpose,
  # 5b410d2 plus a clean-only run, stores pip_pc and pip_tm, synthetic GROUP
  # data at the gdm mean, one log line per save, and the gdm group data type
  # for GROUP files that have none; then PFW use_groupdata decides whether a
  # GROUP file is used (0491280). M3 December 18: the welfare floor by PPP
  # round and price checks (f196cb6), and the shared list records the
  # validated source and the saved clean file (97507a8). M3 December 22,
  # branch fix/m3-partial-run-code-record: each file is judged by its own
  # code record, so a run for some countries no longer hides that the files
  # of the others were built with older code. M3 December 23, branch
  # feat/m3-working-version (local commit): one survey's failure never stops
  # the run, GDP and private consumption are optional, the full check runs
  # once per checkpoint instead of at each save, grouped files by area get
  # the weight of their population, one stage saves every survey estimate,
  # and the steps work on several surveys at the same time.
  pipdata = paste0(
    "local:", pipdata_checkout, "@101d942b48c11e6725903dc90958edc1373f6930"
  ),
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

# A reference "local:<folder>@<commit>" installs a commit of a local Git
# checkout that is not pushed yet (step 1 decision D11 of M3): the commit is
# cloned from the folder, so uncommitted files there are never installed.
install_local_commit <- function(reference) {
  pattern <- "^local:(.+)@([0-9a-f]{40})$"
  parts <- regmatches(reference, regexec(pattern, reference))[[1L]]
  stopifnot(length(parts) == 3L)
  remotes::install_git(
    paste0("file://", parts[[2L]]),
    ref          = parts[[3L]],
    lib          = main_library,
    dependencies = FALSE,
    upgrade      = "never",
    force        = TRUE,
    quiet        = TRUE
  )
}

for (reference in references) {
  message("Installing ", reference)
  if (startsWith(reference, "local:")) {
    install_local_commit(reference)
    next
  }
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
