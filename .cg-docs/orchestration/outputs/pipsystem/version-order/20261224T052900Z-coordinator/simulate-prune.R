# The rule against today's time order on random histories WITH pruning. Two
# worlds get the same saves, clocks and prunings: "today" (only today's rule)
# and "change" (new and old stamps in turns; an old stamp prunes by time).
# Rscript simulate-prune.R <R/version_store.R with .st_newest_first>
source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R"); use_main_library()
suppressPackageStartupMessages(library(data.table)); `%||%` <- rlang::`%||%`; setDTthreads(1L)
for (e in parse(commandArgs(TRUE)[1L])) if (length(e) == 3L && as.character(e[[2L]])[1L] %in% c(".st_newest_first", ".st_no_time")) eval(e)
by_time <- function(v) order(v$created_at, v$version_id, decreasing = TRUE)
prune <- function(v, first, how, value) {
  i <- first(v)
  keep <- if (how == "n") head(i, value) else i[v$created_at[i] >= value]
  v[sort(unique(c(i[1L], keep)))]
}
set.seed(20261224); n <- 8000L
count <- c(reads = 0, last_save_worse = 0, last_save_better = 0, same_rows_worse = 0,
           same_rows_better = 0, last_save_lost_worse = 0, new_only_wrong = 0, order_moved = 0, moved_to_worse = 0)
for (h in seq_len(n)) {
  new_only <- h %% 4L == 0L; good <- h %% 3L == 0L
  T <- C <- NULL; k <- 0L
  for (g in seq_len(sample(3:8, 1L))) {
    new <- new_only || runif(1) < .5
    if (is.null(C) || runif(1) < .6) {
      size <- sample(3L, 1L); id <- k + seq_len(size)
      rows <- data.table(artifact_id = "f", true = id, created_at = sprintf("%03d", if (good) id else sample(30L, size, TRUE)),
        version_id = sprintf("%05d", sample(99999L, size)))
      rows <- rows[sample(size)]; top <- max(0L, C$save_number, na.rm = TRUE)
      T <- rbind(T, rows)
      C <- rbind(C, copy(rows)[, save_number := if (new) top + true - k else NA_integer_]); k <- k + size
    } else {
      how <- sample(c("n", "days"), 1L); value <- if (how == "n") sample(3L, 1L) else sprintf("%03d", sample(30L, 1L))
      was <- C$true[.st_newest_first(C)]
      T <- prune(T, by_time, how, value)
      C <- prune(C, if (new) .st_newest_first else by_time, how, value)
      now <- C$true[.st_newest_first(C)]; was <- was[was %in% now]
      moved <- !identical(was, now); count["order_moved"] <- count["order_moved"] + moved
      # When the order moves without a save, the first one must be the true last of those left.
      count["moved_to_worse"] <- count["moved_to_worse"] + (moved && now[1L] != max(now))
    }
    a <- C$true[.st_newest_first(C)]; t <- T$true[by_time(T)]; s <- C$true[by_time(C)]
    count <- count + c(1, t[1L] == k && a[1L] != k, a[1L] == k && t[1L] != k,
      s[1L] == max(s) && a[1L] != max(s), a[1L] == max(s) && s[1L] != max(s),
      k %in% T$true && t[1L] == k && !k %in% C$true, new_only && !identical(as.integer(a), sort(C$true, decreasing = TRUE)), 0, 0)
  }
}
cat("histories", n, "\n"); print(count)
