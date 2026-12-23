source("pre.R")
ex <- parse("/Users/acastanedaa/temp/stamp-review/opus2/tests/testthat/test-portable-records.R")
for (e in ex) if (is.call(e) && identical(e[[1]], as.name("<-"))) eval(e, globalenv())
invisible(suppressMessages(st_opts(store_file_hash=TRUE)))
r <- new("A"); s <- list(root=stamp:::.st_normalize_path(r), alias="A"); q <- portable_request(s,"q.rds")
fi <- fs::file_info; k<-0L
g <- function(path,...) { o <- fi(path,...); if (length(path)==1 && grepl("/q.rds$", path) && utils::file_test("-f", path)) { k <<- k+1L; o$size[] <- NA }; o }
bt <- exists("st_batch_start"); if (bt) st_batch_start("A")
testthat::with_mocked_bindings(file_info=g, .package="fs", print(tryCatch(st_save(1L,"q.rds",alias="A",request=q,verbose=FALSE)$version_id, error=function(e) paste("ERROR:", conditionMessage(e)))))
if (bt) print(st_batch_finish())
print(st_versions("q.rds",alias="A")[, .(version_id,size_bytes)])
print(tryCatch(st_save(1L,"q.rds",alias="A",request=q,verbose=FALSE)$version_id, error=function(e) paste("RETRY ERROR:", conditionMessage(e))))
st_restore("q.rds", version=0, alias="A", verbose=FALSE) |> try()
print(tryCatch(st_save(1L,"q.rds",alias="A",request=q,verbose=FALSE)$version_id, error=function(e) paste("RETRY2 ERROR:", conditionMessage(e))))
