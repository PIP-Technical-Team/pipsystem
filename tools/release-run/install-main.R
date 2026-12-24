# Install pipdata's main branch (PROD) and the exact versions of the other
# PIP packages that main asks for, into a library of their own.
#
# From the pipsystem root:
#   Rscript --no-init-file tools/release-run/install-main.R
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

# The versions main asks for are written in pipdata's own DESCRIPTION. It is
# read from GitHub, so the computer needs no local copy of any package.
description_file <- tempfile()
utils::download.file(
  "https://raw.githubusercontent.com/PIP-Technical-Team/pipdata/PROD/DESCRIPTION",
  description_file,
  quiet = TRUE
)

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
  # feat/m3-survey-estimates: averages each statistic over the imputations of
  # an imputed survey.
  pipster = "PIP-Technical-Team/pipster@c0e404ffef9290de597081a371bf9868dfaafa2a",
  pipdata = "PIP-Technical-Team/pipdata@PROD"
)

# Overrides: a version other than the one pipdata's main asks for, each with
# its reason. Remove a line once main asks for that version itself.
overrides <- c(
  # pipfun PROD after pull request 28 was merged (pipfun 1.0.2): finds the
  # pipeline folder when the package loads, and makes new_pip_release()
  # register the release only. pipdata main still pins an older commit.
  pipfun = "PIP-Technical-Team/pipfun@a5b8ca60d180921a373080f6a1da0299ebc2629f",
  # fix/version-order: portable records, checks that incomplete saves cannot
  # be reused, and numbered saves, so the newest version is the last one
  # saved. Install before pipdata on the test release.
  stamp = "randrescastaneda/stamp@615d88beed0025c971586cf08fec8d867c788627",
  # wbpip branch DEV_v2 on 2026-12-24, by its commit, so that every computer
  # gets the version that the saved numbers were made with.
  wbpip = "PIP-Technical-Team/wbpip@a9be74974f41510372dfda2d20f61b5210df0bf5",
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
  # feat/m3-working-version: one survey's failure never stops
  # the run, GDP and private consumption are optional, the full check runs
  # once per checkpoint instead of at each save, grouped files by area get
  # the weight of their population, one stage saves every survey estimate,
  # and the steps work on several surveys at the same time. M3 December 24:
  # a file saved in part is never accepted, imputed surveys are averaged over
  # their imputations, and the estimates use only the file PFW asks for.
  pipdata = "PIP-Technical-Team/pipdata@cf5f5746f272d58305be1bf1a33fec84f9446ebb",
  # Direct GMD reads are optional. This revision also keeps the fix for
  # mixed-case filenames. The private drive setting belongs to the caller.
  dlw = "worldbank/dlw@602de5b76638b475d9adeb79e13adde191e0d758"
)
references[names(overrides)] <- overrides

# The repositories are public. The sign-in only avoids GitHub's limit for
# visitors, so a computer without gh goes on without it.
if (!nzchar(Sys.getenv("GITHUB_PAT")) && nzchar(Sys.which("gh"))) {
  Sys.setenv(GITHUB_PAT = system2("gh", c("auth", "token"), stdout = TRUE))
}

# Optional: package names on the command line install only those.
wanted <- commandArgs(trailingOnly = TRUE)
if (length(wanted)) {
  stopifnot(all(wanted %in% names(references)))
  references <- references[wanted]
}

# The other packages they need (data.table, qs2, ...) are not installed here.
# Without them the install fails with an unclear message, so look first.
needed <- lapply(references, function(reference) {
  description <- tempfile()
  utils::download.file(
    paste0(
      "https://raw.githubusercontent.com/",
      sub("@", "/", reference, fixed = TRUE), "/DESCRIPTION"
    ),
    description,
    quiet = TRUE
  )
  fields <- read.dcf(description, fields = c("Depends", "Imports", "LinkingTo"))
  fields <- unlist(strsplit(fields[!is.na(fields)], ","))
  trimws(sub("[(].*", "", fields))
})
missing_packages <- setdiff(
  unlist(needed),
  c("R", "", names(references), rownames(utils::installed.packages()))
)
if (length(missing_packages)) {
  stop(
    "Nothing was installed. This computer first needs: install.packages(c(",
    paste0('"', missing_packages, '"', collapse = ", "), "))",
    call. = FALSE
  )
}

from_github <- function(reference, quiet) {
  remotes::install_github(
    reference,
    lib          = main_library,
    dependencies = FALSE,
    upgrade      = "never",
    force        = TRUE,
    quiet        = quiet
  )
}

# An organization can refuse a sign-in that it did not approve, also for its
# public repositories (worldbank does, for dlw). The sign-in is optional, so
# a refused one is left out. remotes looks for one again when it gets
# auth_token = NULL; the word FAIL tells it that this computer has none.
from_github_without_sign_in <- function(reference, quiet) {
  sign_ins <- c("GITHUB_PAT", "GITHUB_TOKEN", "GITHUB_PAT_GITHUB_COM")
  before   <- Sys.getenv(sign_ins, unset = NA, names = TRUE)
  before   <- before[!is.na(before)]
  on.exit({
    Sys.unsetenv(sign_ins)
    if (length(before)) {
      do.call(Sys.setenv, as.list(before))
    }
  })
  Sys.unsetenv(sign_ins)
  Sys.setenv(GITHUB_PAT_GITHUB_COM = "FAIL")

  from_github(reference, quiet)
}

install_one <- function(reference, quiet = TRUE) {
  tryCatch(
    from_github(reference, quiet),
    error = function(e) {
      if (!grepl("HTTP error 40[13]", conditionMessage(e))) {
        stop(e)
      }
      message("  GitHub refused this computer's sign-in. Trying without it.")
      from_github_without_sign_in(reference, quiet)
    }
  )
}

is_installed <- function(package, reference) {
  library_folder <- file.path(main_library, package)
  dir.exists(library_folder) && identical(
    utils::packageDescription(package, lib.loc = main_library)$RemoteRef,
    sub("^.*@", "", reference)
  )
}

# When a package cannot be built, remotes only warns, and quiet hides why. So
# look after each one, show the reason, and stop: the next ones need it.
for (package in names(references)) {
  reference <- references[[package]]
  message("Installing ", reference)
  install_one(reference)

  if (!is_installed(package, reference)) {
    message("  It was not installed. Once more, to show the reason:")
    install_one(reference, quiet = FALSE)
  }
  if (!is_installed(package, reference)) {
    stop(package, " was not installed. The reason is above.", call. = FALSE)
  }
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
