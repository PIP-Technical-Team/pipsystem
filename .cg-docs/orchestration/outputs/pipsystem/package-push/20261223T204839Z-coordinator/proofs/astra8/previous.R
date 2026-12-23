source("common.R")
old <- new.env(parent=asNamespace("stamp"))
sys.source("previous-batch.R", envir=old)
with(old,source("body.R", local=TRUE))
