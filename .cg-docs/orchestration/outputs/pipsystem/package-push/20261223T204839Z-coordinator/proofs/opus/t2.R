source("ph.R")
mk <- function(a){ r <- new(a); list(root=stamp:::.st_normalize_path(r), alias=a) }
run <- function(a, hide, fork, seedver=FALSE) {
  s <- mk(a); if (seedver) st_save(0, "old.rds", alias=a, verbose=FALSE)
  st_batch_start(a)
  work <- function(i) { portable_failure(s, portable_request(s, paste0("r",i,".rds"))); st_save(i, paste0("p",i,".rds"), alias=a, verbose=FALSE); st_batch_take() }
  ent <- if (fork) parallel::mclapply(1:4, work, mc.cores=4, mc.preschedule=FALSE) else lapply(1:4, work)
  ent <- unlist(ent, recursive=FALSE)
  p <- .st_catalog_path(a); id <- .st_read_qs2(p)$store_id
  if (hide) file.rename(p, paste0(p, ".away"))
  n <- tryCatch(st_batch_finish(ent), error=function(e) conditionMessage(e))
  st <- tryCatch(st_execution_info("r1.rds", alias=a)$state, error=function(e) conditionMessage(e))
  cat(a, "| finish:", n[1], "| ID before", substr(id,1,8), "after", substr(.st_read_qs2(if (file.exists(p)) p else paste0(p,".away"))$store_id %||% "NONE",1,8), "| record r1:", st, "\n")
  if (!is.null(st_state_get("batch"))) st_state_set(batch=NULL)
}
run("fork_ok", FALSE, TRUE); run("fork_hidden", TRUE, TRUE); run("same_hidden", TRUE, FALSE); run("fork_hidden_old", TRUE, TRUE, TRUE)
s <- mk("again"); st_batch_start("again")
e <- parallel::mclapply(1:2, function(i) { portable_failure(s, portable_request(s, paste0("r",i,".rds"))); st_save(i, paste0("p",i,".rds"), alias="again", verbose=FALSE); st_batch_take() }, mc.cores=2)
p <- .st_catalog_path("again"); file.rename(p, paste0(p,".away")); st_batch_finish(unlist(e, recursive=FALSE))
print(tryCatch(portable_failure(s, portable_request(s,"r1.rds")), error=conditionMessage))
