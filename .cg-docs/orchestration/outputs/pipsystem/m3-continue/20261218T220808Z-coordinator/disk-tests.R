source("/Users/acastanedaa/Developer/pip/pipsystem/tools/release-run/main-library.R"); use_main_library()
# Rerun the four stalled selections on invented fixtures, local temp folder.
pkg <- "/Users/acastanedaa/Developer/pip/pipdata"
sel <- list(
  list(f = "test-pd-run-pipeline.R",
       d = "a country choice processes that country and leaves the others as they are"),
  list(f = "test-pd-run-pipeline.R",
       d = "a survey outside the scope that cannot match its inputs does not stop the run"),
  list(f = "test-m2-engine-authority.R",
       d = "M2 deterministic failure feedback preserves governing ID across blocks"),
  list(f = "test-dependency-execution.R",
       d = "a survey not validated now is listed and does not block planning")
)
cat("tempdir:", tempdir(), "\n")
for (s in sel) {
  r <- testthat::test_file(
    file.path(pkg, "tests/testthat", s$f), desc = s$d,
    package = "pipdata", load_package = "source",
    reporter = "summary", stop_on_failure = FALSE
  )
  df <- as.data.frame(r)
  cat(sprintf("RESULT | %s | %s | tests=%d failed=%d skipped=%d error=%s\n",
    s$f, s$d, sum(df$nb), sum(df$failed), sum(df$skipped), any(df$error)))
}
