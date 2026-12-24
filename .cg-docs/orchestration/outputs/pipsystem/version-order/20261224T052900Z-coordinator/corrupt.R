source("/Users/acastanedaa/temp/pip-runs/version-order/review/setup.R")
# 1..3 saved; one row then loses its time (NA or ""). number: keep / drop all / that row only
play <- function(tag, days, bad, value, numbers, policy) {
  fresh(); ids <- setNames(vapply(1:3, function(i) sv(i, days[i]), ""), 1:3)
  cat <- .st_catalog_read("s")
  cat$versions$created_at[bad] <- value
  if ("save_number" %in% names(cat$versions)) {
    if (numbers == "none") cat$versions$save_number <- NULL
    if (numbers == "bad row") cat$versions$save_number[bad] <- NA_integer_
  }
  .st_catalog_write(cat, "s")
  cat("\n##", tag, "\n"); show("before", ids)
  r <- tryCatch(quiet(st_prune_versions(policy = policy, dry_run = FALSE, alias = "s")), error = function(e) cat("ERROR", conditionMessage(e), "\n"))
  show("after", ids)
}
play("A old catalog, row 1 NA time, keep 2", 1:3, 1, NA, "none", 2)
play("B numbered, row 3 empty time, keep 1", 1:3, 3, "", "all", 1)
play("C numbered, row 3 empty time, keep 2", 1:3, 3, "", "all", 2)
play("D clock back, last row by older stamp has empty time, keep 1", c(9, 5, 3), 3, "", "bad row", 1)
play("E numbered, row 1 NA time, keep 1", 1:3, 1, NA, "all", 1)
play("F old catalog, row 1 NA time, keep 1", 1:3, 1, NA, "none", 1)
play("G numbered, last row NA time, keep 2", 1:3, 3, NA, "all", 2)
play("H old catalog, row 1 NA, days that keep all but 2", c(1,1,28), 1, NA, "none", list(n = 2, days = 1))
