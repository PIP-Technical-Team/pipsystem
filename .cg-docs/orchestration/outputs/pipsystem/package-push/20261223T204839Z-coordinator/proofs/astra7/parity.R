source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R")
use_main_library()
suppressMessages(pkgload::load_all(commandArgs(TRUE)[1]))
st_opts_reset()
root <- tempfile()
for(a in c("a","b")) st_init(file.path(root,a),alias=a,verbose=FALSE)
batch <- exists("st_batch_start")
st_init(file.path(root,"a"),alias="aa",verbose=FALSE)
s <- function(i,f,a="a",p=NULL) st_save(i,f,alias=a,parents=p,verbose=FALSE)
p <- s(-1L,"p.rds")
pp <- list(list(path=p$path,version_id=p$version_id))
files <- c("x.rds","y.rds")
for(f in files) invisible(s(0L,f,p=pp))
worker <- function(f){
  v <- s(1L,f,p=pp)
  invisible(s(2L,f,"aa",list(list(path=v$path,version_id=v$version_id))))
  if(batch) rev(st_batch_take())
}
if(batch) {
  st_batch_start(c("a","aa"))
  notes <- do.call(c,parallel::mclapply(files,worker,mc.cores=2))
  stopifnot(st_batch_finish(c(notes,notes))==4L)
} else for(f in files) worker(f)
d <- .st_catalog_read("a")
v <- d$versions
a <- d$artifacts
z <- d$parents_index
label <- function(id) {
  f <- basename(a$path[match(v$artifact_id[match(id,v$version_id)],a$artifact_id)])
  paste(f,st_load_version(f,id,alias="a",verbose=FALSE),sep="=")
}
cat("versions",sort(sapply(v$version_id,label)),"\n")
cat("latest and counts",sort(paste(sapply(a$latest_version_id,label),a$n_versions,sep="/")),"\n")
cat("parents",sort(paste(sapply(z$child_version_id,label),sapply(z$parent_version_id,label),sep="<-")),"\n")
