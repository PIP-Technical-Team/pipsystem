# Seconds per save in a batch, made-up files on kilo_temp, old and new code in turn.
# Rscript timing.R <old|new package folder> <label> <n>
args <- commandArgs(trailingOnly = TRUE)
hub <- "/Users/acastanedaa/Developer/pip-backend-v2/pipsystem"
source(file.path(hub, "tools/release-run/main-library.R")); use_main_library()
setwd(hub)
source("experiments/one-survey/local-root.R")
suppressMessages(pkgload::load_all(args[[1L]], quiet = TRUE))
base <- kilo_temp_path("m3-stamp-repair")
dir.create(base, showWarnings = FALSE)
stopifnot(dir.exists(base))
root <- file.path(base, paste0(args[[2L]], "-", Sys.getpid()))
st_opts_reset()
suppressWarnings(st_init(root, alias = "timing", verbose = FALSE))
n <- as.integer(args[[3L]])
set.seed(1)
rows <- lapply(seq_len(n + 1L), function(i) data.frame(id = 1:20000, w = runif(20000)))
invisible(st_save(rows[[n + 1L]], "warm.qs2", alias = "timing", verbose = FALSE))
st_batch_start("timing")
new <- system.time(for (i in seq_len(n)) {
  st_save(rows[[i]], sprintf("f%d.qs2", i), alias = "timing", verbose = FALSE)
})[["elapsed"]]
again <- system.time(for (i in seq_len(n)) {
  st_save(rows[[i]][1:19999, ], sprintf("f%d.qs2", i), alias = "timing", verbose = FALSE)
})[["elapsed"]]
finish <- system.time(k <- st_batch_finish())[["elapsed"]]
cat(sprintf("%s\tnew file %.2f s/save\tnew version %.2f s/save\tfinish %.2f s\trecorded %d\n",
  args[[2L]], new / n, again / n, finish, k))
unlink(root, recursive = TRUE)
