source("pre.R"); options(warn=-1)
ns <- asNamespace("stamp"); fsn <- asNamespace("fs")
if (!exists(".st_catalog_read_disk", ns)) .st_catalog_read_disk <- function(p) ns$.st_read_qs2(p)
F <- new.env(); F$fn <- ""; F$k <- 0L; F$n <- 0L; F$mode <- ""
real <- list(file_exists=fs::file_exists, dir_exists=fs::dir_exists, file_info=fs::file_info, file_move=fs::file_move)
hit <- function(fn) { if (F$fn != fn) return(FALSE); F$n <- F$n + 1L; F$n == F$k }
boom <- function() switch(F$mode, stop=stop("drive error"), int=rlang::interrupt())
fsm <- list(
 file_exists=function(path) { o <- real$file_exists(path); if (hit("file_exists")) { if (F$mode=="hide") o[] <- FALSE else boom() }; o },
 dir_exists=function(path) { o <- real$dir_exists(path); if (hit("dir_exists")) { if (F$mode=="hide") o[] <- FALSE else boom() }; o },
 file_info=function(path,...) { o <- real$file_info(path,...); if (hit("file_info")) { if (F$mode=="hide") { o$type[] <- NA; o$size[] <- NA } else boom() }; o },
 file_move=function(path,new_path) { h <- hit("file_move"); if (h && F$mode!="after") { if (F$mode=="hide") stop("x") else boom() }; o <- real$file_move(path,new_path); if (h) stop("after"); o })
bm <- list(
 dir.exists=function(paths) { o <- base::dir.exists(paths); if (hit("dir.exists")) { if (F$mode=="hide") o[] <- FALSE else boom() }; o },
 file.size=function(...) { o <- base::file.size(...); if (hit("file.size")) { if (F$mode=="hide") o[] <- NA else boom() }; o },
 file.info=function(...) { o <- base::file.info(...); if (hit("file.info")) { if (F$mode=="hide") o$size <- NA else boom() }; o },
 unlink=function(x,...) { if (hit("unlink")) { if (F$mode=="hide") return(0L) else boom() }; base::unlink(x,...) },
 writeBin=function(object,con,...) { if (hit("writeBin")) { if (F$mode=="hide") object <- object[seq_len(length(object)%/%2)] else boom() }; base::writeBin(object,con,...) })
for (n in names(bm)) { try(unlockBinding(n, ns), silent=TRUE); assign(n, bm[[n]], envir=ns) }
for (n in names(real)) { unlockBinding(n, fsn) ; assign(n, fsm[[n]], envir=fsn) }
st_opts(store_file_hash = Sys.getenv("FH")=="1") |> suppressMessages() |> invisible()
attempt <- function(e) tryCatch(force(e), interrupt=function(c) structure(list(msg="interrupt"),class="bad"), error=function(c) structure(list(msg=conditionMessage(c)),class="bad"))
chk <- function(tag, a, saved, livechk=TRUE) {
  F$fn <- ""; pr <- character()
  cat0 <- tryCatch(.st_catalog_read_disk(.st_catalog_path(a)), error=function(e) NULL)
  if (is.null(cat0)) return(cat(tag, "CATALOG UNREADABLE\n"))
  for (s in saved) { ok <- s$v %in% cat0$versions$version_id; if (!ok) pr <- c(pr, paste("not recorded", s$f, s$x)) else {
     o <- tryCatch(st_load_version(s$f, s$v, alias=a, verbose=FALSE), error=function(e) conditionMessage(e)); if (!identical(o, s$x)) pr <- c(pr, paste("bad snapshot", s$f)) } }
  if (length(saved)) { cn <- cat0$versions[, .N, by=artifact_id]; m <- merge(cn, cat0$artifacts, by="artifact_id", all=TRUE); if (!identical(m$N, m$n_versions)) pr <- c(pr, "n_versions wrong") }
  if (anyDuplicated(cat0$versions$version_id)) pr <- c(pr,"dup")
  if (anyNA(cat0$versions$size_bytes)) pr <- c(pr, "NA size")
  vd <- cat0$versions$version_id
  for (i in seq_len(nrow(cat0$versions))) { p <- cat0$artifacts$path[match(cat0$versions$artifact_id[i], cat0$artifacts$artifact_id)]; o <- tryCatch(st_load_version(basename(p), vd[i], alias=a, verbose=FALSE), error=function(e) conditionMessage(e)); if (!identical(st_hash_obj(o), cat0$versions$content_hash[i])) pr <- c(pr, paste("recorded version unreadable/wrong", basename(p))) }
  if (livechk) for (f in unique(vapply(saved, `[[`, "", "f"))) { last <- Filter(function(s) s$f==f, saved); last <- last[[length(last)]]; o <- tryCatch(st_load(f, alias=a, verbose=FALSE), error=function(e) conditionMessage(e)); if (!identical(o,last$x)) pr <- c(pr, paste("live differs", f)) }
  if (length(pr)) cat(tag, "->", paste(unique(pr), collapse="; "), "\n")
}
run <- function(batch, fmt, fn, mode, k) {
  F$fn <- ""; st_state_set(batch=NULL); base::rm(list="z", envir=.stamp_aliases) |> try(silent=TRUE) |> suppressWarnings(); a <- "z"; suppressMessages(st_opts(meta_format=fmt[1])); r <- new(a)
  saved <- list(); add <- function(f,x) { s <- attempt(st_save(x,f,alias=a,verbose=FALSE)); if (!inherits(s,"bad") && is.null(s$error) && !is.null(s$version_id)) saved[[length(saved)+1L]] <<- list(f=f,x=x,v=s$version_id) else saved <<- Filter(function(z) z$f!=f || TRUE, saved); s }
  add("f.rds", 1); suppressMessages(st_opts(meta_format=fmt[2]))
  F$fn <- fn; F$mode <- mode; F$k <- k; F$n <- 0L; failed <- character()
  if (batch) { b <- attempt(st_batch_start(a)); if (inherits(b,"bad")) st_batch_start(a) }
  for (z in list(list("f.rds",2), list("g.rds",3), list("g.rds",3), list("f.rds",1))) { s <- add(z[[1]],z[[2]]); if (inherits(s,"bad") || !is.null(s$error)) failed <- c(failed, z[[1]]) }
  if (batch) { b <- attempt(st_batch_finish()); if (inherits(b,"bad")) { b <- attempt(st_batch_finish()); if (inherits(b,"bad")) cat("finish fails twice", fn, mode, k, b$msg, "\n") } }
  reached <- F$n >= k; F$fn <- ""
  chk(paste(basename(PKG), if (batch) "batch" else "ordinary", paste(fmt,collapse=">"), fn, mode, k), a, saved, livechk=!length(failed))
  # redo: every object can be saved and is then recorded
  st_state_set(batch=NULL)
  for (z in list(list("f.rds",1), list("g.rds",3))) { s <- attempt(st_save(z[[2]],z[[1]],alias=a,verbose=FALSE)); if (inherits(s,"bad")||is.null(s$version_id)) cat("redo fails", fn, mode, k, "\n") else if (!identical(st_load_version(z[[1]], st_latest(z[[1]],alias=a), alias=a, verbose=FALSE), z[[2]]) || !identical(st_load(z[[1]],alias=a,verbose=FALSE), z[[2]])) cat("redo wrong", fn, mode,k,"\n") }
  base::unlink(r, recursive=TRUE); reached
}
tot <- 0
for (batch in if (basename(PKG)=="fold") FALSE else c(TRUE,FALSE)) for (fmt in list(c("json","json"), c("json","qs2"), c("both","json"), c("qs2","both")))
 for (fn in c(names(real), names(bm))) for (mode in c("hide","stop","int", if (fn=="file_move") "after")) { k <- 1L; while (k < 60 && run(batch, fmt, fn, mode, k)) { k <- k+1L; tot <- tot+1 } }
cat("cases", tot, "\n")
