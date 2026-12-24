# The rule against today's time order on random histories of one file: new and
# old stamps save in turns or in batches (an old batch may record its notes in
# any order; a new one too), clocks may step back. True order = order of saves.
# Rscript simulate.R <R/version_store.R of the prototype>
source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R"); use_main_library()
suppressPackageStartupMessages(library(data.table)); `%||%` <- rlang::`%||%`; setDTthreads(1L)
for (e in parse(commandArgs(TRUE)[1L])) if (length(e) == 3L && identical(as.character(e[[2L]])[1L], ".st_newest_first")) eval(e)
set.seed(20261224); n <- 6000L; count <- c(new_only_wrong = 0, worse_newest = 0, worse_order = 0, better = 0, time_wrong = 0)
for (i in seq_len(n)) {
  new_only <- i %% 3L == 0L; good_clock <- i %% 2L == 0L
  v <- NULL; k <- 0L
  for (g in seq_len(sample(4L, 1L))) {
    size <- sample(3L, 1L); new <- new_only || runif(1) < .5
    top <- max(0L, v$save_number, na.rm = TRUE)
    rows <- data.table(artifact_id = "f", true = k + seq_len(size),
      save_number = if (new) top + seq_len(size) else NA_integer_)
    v <- rbind(v, rows[sample(size)]); k <- k + size
  }
  clock <- if (good_clock) seq_len(k) else sample(k, k, TRUE)
  v[, `:=`(created_at = sprintf("%03d", clock[true]), version_id = sprintf("%05d", sample(99999L, .N)))]
  rule <- v$true[.st_newest_first(v)]; time <- v[order(-created_at, -version_id)]$true; right <- k:1
  ok <- function(x) c(identical(x[1L], right[1L]), identical(as.integer(x), right))
  a <- ok(rule); b <- ok(time)
  count <- count + c(new_only && !a[2L], b[1L] && !a[1L], b[2L] && !a[2L], a[1L] && !b[1L], !b[1L])
}
cat("histories", n, "\n"); print(count)
