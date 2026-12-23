source("common.R")
prior <- new.env(parent=asNamespace("stamp"))
sys.source("old-batch.R",envir=prior)
testthat::with_mocked_bindings({
  source("body.R",local=TRUE)
}, .st_batch_catalog=prior$.st_batch_catalog,.package="stamp")
