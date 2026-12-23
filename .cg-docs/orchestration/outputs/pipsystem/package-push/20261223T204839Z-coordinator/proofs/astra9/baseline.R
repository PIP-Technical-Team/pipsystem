source("/Users/acastanedaa/Developer/pip-backend-v2/pipsystem/tools/release-run/main-library.R")
use_main_library()
suppressMessages(pkgload::load_all("/Users/acastanedaa/temp/stamp-review/pub"))
st_init(tempfile(), verbose = FALSE)
p <- st_save(1, "p.rds", verbose = FALSE)
k <- st_save(10, "k.rds", parents = list(list(path = p$path,
  version_id = p$version_id)), verbose = FALSE)

p2 <- st_save(2, "p.rds", verbose = FALSE)
cat("planned", nrow(st_plan_rebuild(p$path)), "stale", st_is_stale(k$path),"\n")
