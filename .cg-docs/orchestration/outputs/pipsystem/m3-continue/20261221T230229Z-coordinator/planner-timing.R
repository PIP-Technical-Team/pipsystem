# How long does stamp's planner take when every file is current? Small
# made-up files in a new subfolder of <root>, deleted at the end.
# Usage, from pipsystem: Rscript planner-timing.R <root> <label>
source("tools/release-run/main-library.R"); use_main_library()
arguments <- commandArgs(trailingOnly = TRUE)
base <- file.path(arguments[[1L]], paste0("m3-planner-timing-", Sys.getpid()))
stopifnot(dir.exists(arguments[[1L]]), !dir.exists(base))
started <- Sys.time()
spent <- function() as.numeric(difftime(Sys.time(), started, units = "secs"))
budget <- 75
sha <- function(x) digest::digest(x, algo = "sha256")
request <- function(i, code = "v1") {
  # Six named inputs, as the price adjustment stage has.
  parts <- c(calculation = code, clean_data = i, metadata = i, aux_cpi = i,
             aux_ppp = i, aux_pop = i)
  list(
    schema = 1L, path = file.path(base, sprintf("f%05d.rds", i)),
    root = TRUE, parents = list(), required_components = names(parts),
    components = lapply(as.list(parts), function(v) list(
      hash = sha(v), algorithm = "sha256", schema = "demo-v1")),
    semantic_schema = NULL, semantic = list(), format = "rds"
  )
}
plan <- function(requests) stamp::st_plan_rebuild(
  vapply(requests, `[[`, "", "path"), include_targets = TRUE,
  requests = requests)
seconds <- function(code) system.time(code)[["elapsed"]]

tryCatch({
  dir.create(base)
  stamp::st_init(base, alias = "timing", verbose = FALSE)
  done <- 0L
  build_each <- 0
  for (n in c(10L, 20L, 40L, 80L, 160L)) {
    if (spent() + build_each * (n - done) > budget) {
      cat(arguments[[2L]], "| stopped before", n, "files: time limit\n")
      break
    }
    new <- lapply(seq(done + 1L, n), request)
    build <- seconds(stamp::st_rebuild(plan(new), rebuild_fun = function(
      path, parents) list(x = basename(path), format = "rds")))
    build_each <- build / length(new)
    done <- n
    all <- lapply(seq_len(n), request)
    time <- vapply(1:2, function(k) seconds(p <<- plan(all)), 0)
    cat(sprintf(
      "%s | files %3d | save %.2f s each | plan %.2f and %.2f s, %.0f ms per file | current %d\n",
      arguments[[2L]], n, build_each, time[[1L]], time[[2L]],
      1000 * min(time) / n, sum(p$decision == "skip")))
  }
}, finally = {
  unlink(base, recursive = TRUE)
  cat(arguments[[2L]], "| test folder deleted:", !dir.exists(base),
      "| total", round(spent()), "s\n")
})
