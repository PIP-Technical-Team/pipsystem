source("init.R")
testthat::test_dir(file.path(Sys.getenv("A"), "tests/testthat"),
  filter="^batch$|^lock-unsupported$", load_package="none",env=environment(),
  reporter="summary",stop_on_failure=TRUE)
