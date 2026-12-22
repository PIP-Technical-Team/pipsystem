# Temporary folder only. After a failure and a corrected input, which actions
# release the file in stamp? Two kinds of error, with and without a review.
source("tools/release-run/main-library.R"); use_main_library()
suppressMessages(library(data.table))
sha <- function(x) digest::digest(x, algo = "sha256")
base <- tempfile("release-"); dir.create(base)
stamp::st_init(base, alias = "release_test", verbose = FALSE)
request <- function(id, input, review = NULL) {
  r <- list(
    schema = 1L, path = file.path(base, paste0(id, ".rds")), root = TRUE,
    parents = list(), required_components = c("calculation", "input"),
    components = lapply(list(calculation = "v1", input = input), function(v)
      list(hash = sha(v), algorithm = "sha256", schema = "demo-v1")),
    semantic_schema = NULL, semantic = list(), format = "rds"
  )
  if (!is.null(review)) r$review <- list(outcome_id = review)
  r
}
plan <- function(r) stamp::st_plan_rebuild(
  r$path, include_targets = TRUE, requests = list(r))
rows <- list()
for (kind in c("stamp_deterministic_failure", "some_other_error")) {
  first <- request(kind, "bad price")
  failed <- stamp::st_rebuild(plan(first), rebuild_fun = function(path, parents)
    rlang::abort("Made-up failure.", class = kind))
  id <- failed$outcome_id[[1L]]
  try_one <- function(label, r) {
    p <- plan(r)
    rows[[length(rows) + 1L]] <<- data.table(
      error = kind, after = label, decision = p$decision, reason = p$reason)
  }
  try_one("nothing", first)
  try_one("input corrected", request(kind, "good price"))
  try_one("review only", request(kind, "bad price", id))
  try_one("input corrected and review", request(kind, "good price", id))
}
print(rbindlist(rows))
unlink(base, recursive = TRUE)
