# Made-up files in one folder of this Mac. Does the new stamp give the same
# answers as df67ba4 on a store that df67ba4 saved, at its own address?
# Usage, from pipsystem, through with-stamp.R:
#   ... old-store.R make <folder> <answers.rds>     (with df67ba4)
#   ... old-store.R read <folder> <answers.rds>     (with either stamp)
#   ... old-store.R compare <answers 1.rds> <answers 2.rds>
arguments <- commandArgs()
action <- arguments[[1L]]
folder <- arguments[[2L]]
options(cli.default_handler = function(...) NULL)

if (action == "compare") {
  a <- readRDS(folder)
  b <- readRDS(arguments[[3L]])
  for (name in names(a)) {
    cat(sprintf("%-28s", name),
        if (identical(a[[name]], b[[name]])) "same" else "DIFFERENT", "\n")
  }
  if (!identical(a, b)) print(all.equal(a, b))
  quit(save = "no")
}

stamp::st_opts(store_file_hash = TRUE)
stamp::st_init(folder, alias = "old", verbose = FALSE)
part <- function(x) list(hash = secretbase::sha256(x), algorithm = "sha256",
                         schema = "demo-v1")
request <- function(file, parents = character(), code = "v1") {
  pins <- lapply(parents, function(p) list(
    path = file.path(folder, p), version_id = stamp::st_latest(p, "old")))
  list(schema = 1L, path = file.path(folder, file), root = !length(pins),
       parents = pins, required_components = "calculation",
       components = list(calculation = part(code)), semantic_schema = NULL,
       semantic = list(), format = "rds")
}
plan <- function(requests) stamp::st_plan_rebuild(
  vapply(requests, `[[`, "", "path"), include_targets = TRUE,
  requests = requests)
run <- function(requests, value = "x") stamp::st_rebuild(plan(requests),
  function(path, parents) list(x = paste(value, basename(path)), format = "rds"))

if (action == "make") {
  save <- function(x, f, parents = NULL) stamp::st_save(x, f, alias = "old",
    parents = parents, verbose = FALSE)
  raw <- save(1:3, "Raw_B.rds")
  save(4:6, "Price_A.rds", list(list(path = file.path(folder, "Raw_B.rds"),
                                     version_id = raw$version_id)))
  run(list(request("b_list.rds")))
  run(list(request("COL_2010.rds", c("b_list.rds", "Price_A.rds"))))
  # b_list gets a new version; COL_2010 still needs the first one.
  run(list(request("b_list.rds", code = "v2")), value = "y")
  run(list(request("Gone.rds")))
  unlink(file.path(folder, "Gone.rds", "Gone.rds"))
  for (class in c("deterministic", "external", "unknown")) {
    file <- paste0("fail_", class, ".rds")
    stamp::st_record_outcome(file, "failed", request(file), alias = "old",
      failure = list(class = class, message = "made-up"))
  }
}

info <- function(file) {
  x <- stamp::st_execution_info(file, alias = "old")
  x[c("state", "reason", "version_id", "receipt_id", "outcome_id")]
}
show <- function(p) as.data.frame(p[order(p$path), c("path", "level",
  "decision", "reason", "latest_version_before", "receipt_id")],
  row.names = NULL)
files <- c("b_list.rds", "COL_2010.rds", "Gone.rds", "fail_deterministic.rds",
           "fail_external.rds", "fail_unknown.rds")
old_pin <- request("COL_2010.rds", c("b_list.rds", "Price_A.rds"))
old_pin$parents[[1L]]$version_id <-
  tail(stamp::st_versions("b_list.rds", "old")$version_id, 1L)
same <- list(request("b_list.rds", code = "v2"), old_pin,
             request("Gone.rds"), request("fail_deterministic.rds"),
             request("fail_external.rds"), request("fail_unknown.rds"))
changed <- lapply(files, request, code = "v3")
p <- plan(same)
pruned <- suppressMessages(stamp::st_prune_versions(policy = 1, dry_run = TRUE,
                                                    alias = "old"))
answers <- list(
  "plan, nothing changed" = show(p),
  "request id when current" = p$request_id[p$decision == "skip"],
  "plan, new parent version" = show(plan(list(
    request("COL_2010.rds", c("b_list.rds", "Price_A.rds"))))),
  "plan, code changed" = show(plan(changed)),
  "what each record says" = lapply(files, info),
  "protected from deletion" = as.data.frame(pruned[, c("artifact_path",
    "version_id", "protected", "reason")]),
  "really deleting" = tryCatch({
    suppressMessages(stamp::st_prune_versions(policy = 1, dry_run = FALSE,
                                              alias = "old")); "deleted"
  }, error = conditionMessage)
)
saveRDS(answers, arguments[[3L]])
print(answers[["plan, nothing changed"]][, c("decision", "reason")])
print(answers[["protected from deletion"]][, c("protected", "reason")])
cat("really deleting:", answers[["really deleting"]], "\n")
