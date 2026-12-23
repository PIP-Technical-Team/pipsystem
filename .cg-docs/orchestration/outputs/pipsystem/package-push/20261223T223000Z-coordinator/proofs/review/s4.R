source("/Users/acastanedaa/temp/pip-runs/pipdata-repair/review/setup.R")
# independent closure of calls: every symbol in each body, both packages
clos <- function(compute) { seen <- character(); q <- all.names(body(compute)); 
  repeat { new <- character(); for (p in c("pipster","wbpip")) { ns <- asNamespace(p); for (n in unique(q)) { id <- paste0(p,"::",n); if (!id %in% seen && exists(n, ns, inherits=FALSE)) { seen <- c(seen,id); o <- get(n,ns); if (is.function(o)) new <- c(new, all.names(body(o)), unlist(lapply(formals(o), all.names))) else cat("  CONSTANT", id, "\n") } } }
    if (!length(new)) break; q <- new }; seen }
for (n in names(.PD_ESTIMATES)) { f <- .PD_ESTIMATES[[n]]$functions; l <- unlist(Map(\(p,x) paste0(p,"::",x), names(f), f)); cl <- clos(.PD_ESTIMATES[[n]]$compute); cat(n, "| unlisted:", setdiff(cl,l), "| listed but unused:", setdiff(l,cl), "\n") }
# old versus new adjust_population on valid data
b <- new.env(parent=asNamespace("pipdata")); sys.source("/Users/acastanedaa/temp/pip-runs/pipdata-repair/review/base/R/pd_deflation.R", b)
set.seed(2); ok <- TRUE
for (i in 1:200) { n <- sample(3:60,1); ar <- sample(c("rural","urban"), n, TRUE); y <- sample(2010:2020,1)
  yrs <- sample(2008:2022, sample(1:4,1)); lv <- c("national","rural","urban"); pop <- runif(length(yrs)*3,1,1e6); names(pop) <- as.vector(outer(yrs,lv,paste,sep="_"))
  w <- runif(n); w[sample(n,1)] <- 0; if (any(tapply(w,ar,sum)==0)) next
  d <- data.table(country_code="A", year=y, area=ar, weight=w, id=1:n)
  a1 <- adjust_population(copy(d),pop); a0 <- b$adjust_population(copy(d),pop); ok <- ok && isTRUE(all.equal(a1,a0,tolerance=0))
  dt <- data.table(country_code="A", survey_year=y, reporting_level=ar, weight=w, id=1:n); pt <- data.table(country_code="A", year=rep(yrs,3), pop_data_level=rep(lv,each=length(yrs)), pop=unname(pop))
  a1 <- adjust_population(copy(dt),copy(pt)); a0 <- b$adjust_population(copy(dt),copy(pt)); ok <- ok && isTRUE(all.equal(a1,a0,tolerance=0)) }
cat("adjust_population same on valid data:", ok, "\n")
# factor area, extra levels
d <- data.table(country_code="A", year=2015, area=factor(c("rural","urban"),levels=c("rural","urban","x")), weight=1); print(adjust_population(d, c("2015_rural"=5,"2015_urban"=7,"2015_national"=12))$weight)
# integer weights over 2^31
d <- data.table(country_code="A", year=2015, area="rural", weight=rep(2000000000L,3)); print(try(adjust_population(d, c("2015_rural"=6e9))$weight))
