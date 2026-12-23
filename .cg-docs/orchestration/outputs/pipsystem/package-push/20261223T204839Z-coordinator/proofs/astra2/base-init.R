source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R")
use_main_library()
pkgload::load_all("/private/tmp/stamp-independent.OFl2Jadd/base")
stopifnot(startsWith(tempdir(), getwd()))
st_opts_reset()
st_opts(meta_format="json",verify_on_load=TRUE)
root <- tempfile(tmpdir=getwd())
a <- "review"
st_init(root, alias=a, verbose=FALSE)
save1 <- function(x, f="x.rds", ...) st_save(x, f, alias=a, verbose=FALSE, ...)
load1 <- function(f="x.rds", v=0) st_load(f, alias=a, version=v, verbose=FALSE)
vers <- function(f="x.rds") nrow(st_versions(f, alias=a))
attempt <- function(expr) tryCatch(expr,error=conditionMessage)
catalog <- .st_catalog_path(a)
store <- list(root=root,alias=a)
portable_request <- function(store, file = "result.rds", inputs = character()) {
  parents <- lapply(inputs, function(input) {
    list(path = file.path(store$root, input),
      version_id = st_latest(input, alias = store$alias))
  })
  calculation <- list(hash = "0123456789abcdef",
    algorithm = "siphash13", schema = "v1")
  list(schema = 1L, path = file.path(store$root, file),
    root = !length(parents), parents = parents,
    required_components = "calculation",
    components = list(calculation = calculation),
    semantic_schema = NULL, semantic = list(), format = "rds")
}
portable_plan <- function(request) {
  st_plan_rebuild(request$path, include_targets = TRUE, requests = list(request))
}
portable_failure <- function(store, request = portable_request(store)) {
  st_record_outcome(request$path, "failed", request, alias = store$alias,
    failure = list(class = "deterministic", message = "Invalid input"))
}
