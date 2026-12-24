# Every way to write a parent's address x moves x damages x pruning: the rebuilt parent is right, or named.
# Usage, from pipsystem: STAMP=<stamp folder> Rscript --no-init-file parent-matrix.R <part> <parts>
arguments <- as.integer(commandArgs(TRUE))
source("tools/release-run/main-library.R"); use_main_library()
pkgload::load_all(Sys.getenv("STAMP"), quiet = TRUE); suppressMessages(library(data.table))
suppressMessages(st_opts(meta_format = "json", versioning = "content", retain_versions = Inf))
box <- as.character(fs::path_real(tempdir()))
homes <- file.path(box, c("one", "two")); fs::dir_create(homes)
home <- function(i) Sys.setenv(HOME = homes[i], R_FS_HOME = homes[i])
cases <- CJ(root = c("~", "full"), typed = c("~/s/sub/a.rds", "F/s/sub/a.rds", "F/s//sub/a.rds", "F/s/x/../sub/a.rds",
    "sub/a.rds", "a.rds", "~/far/z.rds", "F/far/z.rds", "B/s/z.rds"),
  move = c("none", "inside home", "other home", "place of the other store"), pruned = c(FALSE, TRUE),
  damage = c("none", "garbage", "present address", "no parents.json"), live = c("kept", "gone"),
  again = c("none", "~", "full"), siblings = c(FALSE, TRUE), sorted = FALSE)
cases <- cases[seq_len(.N) %% arguments[2L] == arguments[1L] - 1L]
wrong <- 0L; named <- 0L; right <- 0L; over <- 0L
for (i in seq_len(nrow(cases))) {
  rlang::env_unbind(.stamp_aliases, rlang::env_names(.stamp_aliases))
  k <- cases[i]; home(1L); s <- paste0("s", i); f <- paste0("far", i)
  start <- if (k$root == "~") "~" else homes[1L]
  st_init(file.path(start, s), alias = s, verbose = FALSE); st_init(file.path(homes[1L], f), alias = f, verbose = FALSE)
  save <- function(x, file, alias, ...) st_save(x, file, alias = alias, verbose = FALSE, ...)$version_id
  inside <- !grepl("z.rds", k$typed, fixed = TRUE)
  # A store in the other home folder, at the same place in it.
  b <- paste0("b", i); if (startsWith(k$typed, "B")) st_init(file.path(homes[2L], s), alias = b, verbose = FALSE)
  id <- if (inside) save(1L, "sub/a.rds", s) else save(1L, "z.rds", if (startsWith(k$typed, "B")) b else f)
  save(1L, "a.rds", s)
  typed <- sub("/far/", paste0("/", f, "/"), sub("/s/", paste0("/", s, "/"), sub("^B", homes[2L], sub("^F", homes[1L], k$typed)), fixed = TRUE), fixed = TRUE)
  now <- fs::path_expand(file.path(start, s))
  # `a.rds` is typed from the folder sub, so it means sub/a.rds.
  child <- withr::with_dir(file.path(now, if (k$typed == "a.rds") "sub" else ""),
    save(3L, "c.rds", s, parents = list(list(path = typed, version_id = id))))
  if (k$siblings) save(4L, "d.rds", s)
  if (k$pruned && inside) fs::dir_delete(file.path(now, "sub/a.rds/versions", id))
  there <- switch(k$move, none = now, "inside home" = file.path(homes[1L], paste0(s, "-new")), "other home" = file.path(homes[2L], s),
    "place of the other store" = file.path(homes[1L], f))
  if (there == file.path(homes[1L], f)) {
    # The other store was at this address when the child was saved. Both have a z.rds.
    save(9L, "z.rds", s); fs::file_move(there, paste0(there, "-archived"))
  }
  if (dir.exists(there) && there != now) { save(9L, "z.rds", s); fs::file_move(there, paste0(there, "-archived")) }
  if (there != now) fs::file_move(now, there)
  if (k$move == "other home") home(2L)
  use <- if (k$move == "none" && k$again == "none") s else paste0(s, "-again")
  if (use != s) st_init(if (k$again == "~") sub(homes[if (k$move == "other home") 2L else 1L], "~", there, fixed = TRUE) else there, alias = use, verbose = FALSE)
  if (k$live == "gone") fs::file_delete(file.path(there, "c.rds/stmeta/c.rds.stmeta.json"))
  note <- file.path(there, "c.rds/versions", child, "sidecar.json")
  if (k$damage %in% c("garbage", "present address")) {
    text <- readLines(note); at <- grep('^  "path"', text)[1L]
    text[at] <- sprintf('  "path": "%s",', if (k$damage == "garbage") paste0("/~", now, "/c.rds") else file.path(there, "c.rds"))
    writeLines(text, note)
  } else if (k$damage == "no parents.json") fs::file_delete(file.path(dirname(note), "parents.json"))
  r <- .st_catalog_from_folders(use)
  got <- r$catalog$parents_index$parent_artifact_id
  # A parent of the other store has the same identifier as the file that now has its address: only a report tells.
  truth <- if ((grepl("far", k$typed) && k$move == "place of the other store") ||
    (startsWith(k$typed, "B") && k$move == "other home")) "none" else secretbase::siphash13(if (inside) "sub/a.rds" else .st_norm_path(typed))
  told <- "c.rds" %in% r$parents_differ$file
  if (told) named <- named + 1L else if (identical(got, truth)) right <- right + 1L else {
    wrong <- wrong + 1L; cat("SILENT", toString(unlist(k)), "\n") }
  if (told && k$damage == "none" && k$move == "none" && inside && !k$pruned) { over <- over + 1L; cat("NAMED UNDAMAGED", toString(unlist(k)), "\n") }
}
# A copy of a store: the child in the copy names a parent in the original, or in the copy itself. The undamaged list is the truth.
copies <- CJ(root = c("~", "full"), typed = c("~/s/a.rds", "F/s/a.rds", "a.rds", "~/w/a.rds", "F/w/a.rds"), folder = c("s", "w"),
  pruned = c(FALSE, TRUE), advanced = c(FALSE, TRUE), damage = c("none", "garbage", "no parents.json"), live = c("kept", "gone"),
  move = c("none", "place of the original"), sorted = FALSE)
copies <- copies[seq_len(.N) %% arguments[2L] == arguments[1L] - 1L]
for (i in seq_len(nrow(copies))) {
  rlang::env_unbind(.stamp_aliases, rlang::env_names(.stamp_aliases)); home(1L)
  k <- copies[i]; s <- paste0("cs", i); w <- paste0("cw", i)
  full <- function(x) file.path(homes[1L], x)
  st_init(full(s), alias = s, verbose = FALSE)
  id <- st_save(1L, "a.rds", alias = s, verbose = FALSE)$version_id
  fs::dir_copy(full(s), full(w))
  st_init(if (k$root == "~") file.path("~", w) else full(w), alias = w, verbose = FALSE)
  if (k$advanced) st_save(2L, "a.rds", alias = w, verbose = FALSE)
  typed <- sub("/w/", paste0("/", w, "/"), sub("/s/", paste0("/", s, "/"), sub("^F", homes[1L], k$typed), fixed = TRUE), fixed = TRUE)
  child <- withr::with_dir(full(if (k$folder == "s") s else w),
    st_save(3L, "c.rds", alias = w, verbose = FALSE, parents = list(list(path = typed, version_id = id)))$version_id)
  # In the copy, or in the original, whatever the undamaged list says of the spelling.
  mine <- startsWith(k$typed, "~/w") || startsWith(k$typed, "F/w") || (k$typed == "a.rds" && k$folder == "w")
  if (k$pruned) fs::dir_delete(file.path(full(w), "a.rds/versions", id))
  at <- full(w)
  if (k$move != "none") { fs::file_move(full(s), full(paste0(s, "-old"))); fs::file_move(at, full(s)); at <- full(s) }
  use <- if (k$move == "none") w else s
  if (k$live == "gone") fs::file_delete(file.path(at, "c.rds/stmeta/c.rds.stmeta.json"))
  note <- file.path(at, "c.rds/versions", child, "sidecar.json")
  if (k$damage == "garbage") {
    text <- readLines(note); line <- grep('^  "path"', text)[1L]
    text[line] <- sprintf('  "path": "/~%s/c.rds",', full(w)); writeLines(text, note)
  } else if (k$damage != "none") fs::file_delete(file.path(dirname(note), "parents.json"))
  r <- .st_catalog_from_folders(use)
  got <- r$catalog$parents_index[child_version_id == child, parent_artifact_id]
  told <- "c.rds" %in% r$parents_differ$file
  if (told) named <- named + 1L else if (mine == identical(got, secretbase::siphash13("a.rds"))) right <- right + 1L else {
    wrong <- wrong + 1L; cat("SILENT copy", toString(unlist(k)), "\n") }
}
cat("TOTAL right", right, "named", named, "SILENT", wrong, "named without damage", over, "\n")
