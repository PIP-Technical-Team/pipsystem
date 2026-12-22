# Does the time per file stay flat with more files? Local disk, made-up files.
a <- commandArgs(trailingOnly = TRUE)
source(a[[1]]); options(cli.default_handler = function(...) NULL)
stamp::st_init(a[[2]], alias = "timing", verbose = FALSE)
if (a[[3]] == "save") {
  r <- save_files(a[[2]], as.integer(a[[4]]), 400)
  cat("saved", r$saved, "|", round(1000 * r$seconds_each), "ms each\n")
} else for (n in as.integer(strsplit(a[[4]], ",")[[1]])) {
  q <- lapply(seq_len(n), function(i) made_up_request(a[[2]], i))
  order_s <- seconds(stamp:::.st_rebuild_graph(q))
  t <- seconds(p <- make_plan(q))
  cat(a[[3]], "| files", n, "| plan", round(t, 1), "s |", round(1000 * t / n, 1),
      "ms per file | ordering alone", round(order_s, 1), "s | current",
      sum(p$decision == "skip"), "\n")
}
