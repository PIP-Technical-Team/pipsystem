# Exercise the installed stamp decision with made-up saved history. Only
# the request preparation and storage calls are replaced. No worker runs.
source("tools/release-run/main-library.R")
use_main_library()
stopifnot(packageDescription("stamp", fields = "RemoteSha") ==
            "df67ba4b5a8ce37990a14acd008fbdbad62e1c97")
decision <- stamp:::.st_execution_decide
context <- new.env(parent = asNamespace("stamp"))
environment(decision) <- context
context$.st_request_normalize <- function(request, ...) request
context$st_latest <- function(...) NA_character_
request <- list(path = "example.rds", root = TRUE, parents = list(),
                required_components = "source",
                components = list(source = list(
                  algorithm = "example", schema = 1L, digest = "original"
                )))
previous <- list(id = "first", request = request,
                 request_id = stamp:::.st_request_id(request),
                 outcome = "failed_deterministic")
history <- list(previous)
context$.st_execution_records <- function(...) history
# Use an empty path for the missing example. No files are created.
context$.st_execution_path <- function(...) list(storage_path = "")
check <- function(input, expected, reason) {
  result <- decision(input, alias = "example")
  print(c(decision = result$decision, reason = result$reason))
  stopifnot(identical(result$decision, expected),
            identical(result$reason, reason),
            identical(result$outcome_id, "first"))
}

check(request, "blocked", "deterministic_failure")
history <- list(previous, list(outcome = "blocked", request_id = "later"))
check(request, "blocked", "deterministic_failure")
reviewed <- request
reviewed$review <- list(outcome_id = "first")
check(reviewed, "blocked", "review_change_required")
changed <- request
changed$components$source$digest <- "changed"
check(changed, "blocked", "review_required")
changed$review <- reviewed$review
check(changed, "run", "missing_output")
history <- list(previous)
history[[1L]]$outcome <- "failed_external"
check(request, "run", "external_retry")
history[[1L]]$outcome <- "failed_unknown"
check(request, "blocked", "unknown_failure")
