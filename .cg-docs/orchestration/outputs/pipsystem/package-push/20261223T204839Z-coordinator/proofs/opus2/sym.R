source("pre.R")
ex <- parse("/Users/acastanedaa/temp/stamp-review/opus2/tests/testthat/test-portable-records.R")
for (e in ex) if (is.call(e) && identical(e[[1]], as.name("<-"))) eval(e, globalenv())
suppressMessages(st_opts(store_file_hash=TRUE)) |> invisible()
r <- new("A"); lk <- "/private/tmp/op2/s/link"; unlink(lk); file.symlink(r, lk)
print(tryCatch({st_init(lk, alias="B", verbose=FALSE); c(.st_catalog_path("A"), .st_catalog_path("B"))}, error=function(e) conditionMessage(e)))
s <- list(root=stamp:::.st_normalize_path(r), alias="A")
print(portable_request)
st_batch_start("A")
q <- portable_request(s, "q.rds"); 
v <- st_save(1L, "q.rds", alias="A", request=q, verbose=FALSE); print(v$version_id)
print(tryCatch(st_record_outcome("q.rds","failed",q,list(class="unknown",message="m"),alias="A"), error=function(e) conditionMessage(e)))
print(st_batch_finish()); print(st_batch_start("A")); 
u <- st_save(1L, "q.rds", alias="A", request=q, verbose=FALSE); print(u$skipped); print(st_batch_finish())
