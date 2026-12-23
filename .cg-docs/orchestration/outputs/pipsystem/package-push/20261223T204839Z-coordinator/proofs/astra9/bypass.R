source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R")
use_main_library()
suppressMessages(pkgload::load_all("/Users/acastanedaa/temp/stamp-review/astra9"))
st_init(tempfile(), verbose = FALSE)
st_opts(warn_missing_pk_on_load = FALSE)
f <- "x.rds"
old <- st_save(data.frame(id = 1L), f, verbose = FALSE)
st_batch_start("default")
new <- st_save(data.frame(id = 2L), f, verbose = FALSE)
testthat::with_mocked_bindings({
  cat(tryCatch(st_batch_finish(), error = conditionMessage), "\n")
}, .st_catalog_write = function(...) stop("offline"), .package = "stamp")
cat("live", st_load(f, verbose = FALSE)$id,
    "exact", st_load_version(f, old$version_id, verbose = FALSE)$id,
    "should save", st_should_save(f, x = data.frame(id = 2L))$save, "\n")
suppressMessages(st_add_pk(f, "id"))
cat("live key", st_inspect_pk(f), "retry added", st_batch_finish(),
    "saved keys", length(st_read_sidecar(f, version_id = st_latest(f))$pk$keys), "\n")
