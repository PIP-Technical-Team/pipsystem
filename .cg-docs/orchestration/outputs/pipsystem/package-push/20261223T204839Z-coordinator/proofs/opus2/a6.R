source("pre.R")
r <- new("A"); st_save(1,"f.rds",alias="A",verbose=FALSE); p <- .st_catalog_path("A")
st_batch_start("A"); st_save(2,"f.rds",alias="A",verbose=FALSE)
file.rename(p, paste0(p,"x")); print(tryCatch(st_batch_finish(), error=function(e) "FINISH ERROR")); file.rename(paste0(p,"x"), p)
s <- st_save(5,"e.rds",alias="A",verbose=TRUE)   # the user goes on, no batch intended
print(st_catalog_query("A")[, .(basename(path), version_id)]); cat("R ends now\n")
