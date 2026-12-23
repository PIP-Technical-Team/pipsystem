source("init.R")
testthat::test_local("/Users/acastanedaa/temp/stamp-review/astra2",
  filter="^(batch|lock-unsupported|portable-identity|portable-records)$", reporter="summary", stop_on_failure=TRUE)
