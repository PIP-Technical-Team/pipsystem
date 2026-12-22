# Temporary folder only. Does stamp accept its own records when the same store
# is reached through another address (as from Windows and from the Mac)?
source("tools/release-run/main-library.R"); use_main_library()
options(cli.default_handler = function(...) NULL)
request <- function(base) list(
  schema = 1L, path = file.path(base, "a.rds"), root = TRUE, parents = list(),
  required_components = "calculation", components = list(calculation = list(
    hash = digest::digest("v1", "sha256"), algorithm = "sha256",
    schema = "demo-v1")),
  semantic_schema = NULL, semantic = list(), format = "rds")
plan <- function(base) {
  r <- request(base)
  stamp::st_plan_rebuild(r$path, include_targets = TRUE, requests = list(r))
}
first <- tempfile("address-one-"); dir.create(first)
stamp::st_init(first, alias = "one", verbose = FALSE)
invisible(stamp::st_rebuild(plan(first), rebuild_fun = function(path, parents)
  list(x = 1:3, format = "rds")))
p <- plan(first); cat("same address:   ", p$decision, p$reason, "\n")
second <- tempfile("address-two-")
file.rename(first, second)
stamp::st_init(second, alias = "two", verbose = FALSE)
p <- plan(second); cat("other address:  ", p$decision, p$reason, "\n")
cat("version found:  ", !is.na(stamp::st_latest("a.rds", alias = "two")), "\n")
unlink(second, recursive = TRUE)
