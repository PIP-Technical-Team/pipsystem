# India 1977, 1983 and 1987: the file from Datalibweb against both versions of
# our original (PIP-Data_QA). Read only; prints totals by area. December 24, 2026.
suppressPackageStartupMessages(library(data.table))
Q <- "/Volumes/pip/PIP-Data_QA/IND"; D <- "/Volumes/pip/PIP_ingestion_pipeline_v2/dlw_repository/dlw_data"
rd <- function(p) { if (dir.exists(p)) p <- list.files(p, pattern="[.]qs2$", full.names=TRUE)[1]; b <- readBin(p, "raw", 8); for (f in list(function() qs2::qd_read(p), function() qs2::qs_read(p), function() readRDS(p), function() fst::read_fst(p))) { x <- tryCatch(f(), error=function(e) NULL); if (!is.null(x)) return(as.data.table(x)) }; cat("cannot read", basename(p), "first bytes", as.character(b), "\n"); NULL }
show <- function(x, name) { cat("\n##", name, nrow(x), "points\n"); x <- copy(x); for (n in names(x)) if (inherits(x[[n]], "haven_labelled")) set(x, j=n, value=as.vector(x[[n]]))
  v <- vapply(x, function(z) if (uniqueN(z)<=3) paste(unique(as.character(z)), collapse=" | ") else sprintf("<%d values>", uniqueN(z)), ""); print(v[!is.na(v) & v!="" & v!="NA"], quote=FALSE); invisible(x) }

num <- function(x) { x <- as.data.table(x); for (n in names(x)) set(x, j=n, value=as.vector(x[[n]])); x }
gdm <- data.table(y=c(1977,1983,1987), rural=c(78.03361,137.65590,196.84830), urban=c(86.16553,144.66880,202.55220))
pub <- data.table(y=c(1977,1983,1987), mean=c(3.1843,3.4055,3.4230), median=c(2.6910,2.9718,2.9433), gini=c(.2970,.2722,.2754), cpi=c(.04235,.06910,.09782)); 
# lower bound of the Gini from points: everybody in a group has the group's mean
gini <- function(m, w) { o <- order(m); m <- m[o]; w <- w[o]/sum(w); L <- cumsum(m*w)/sum(m*w); 1 - sum(w*(L + c(0, head(L,-1)))) }
for (s in c("1977_NSS","1983_NSS","1987_NSS-SCH1")) { yy <- as.integer(substr(s,1,4)); g <- gdm[y==yy]; p <- pub[y==yy]
  target <- p$mean*19.469*p$cpi*365/12; ushare <- (target-g$rural)/(g$urban-g$rural)
  n <- num(rd(file.path(D, tolower(paste0("IND_", s, "_v01_M_v01_A_GMD_GROUP.qs2")))))
  cat(sprintf("\n== %d  urban share implied by public mean %.3f, public gini %.4f\n", yy, ushare, p$gini))
  for (v in c("V01","V02")) { base <- sprintf("IND_%s_V01_M_%s_A_PIP", s, v); o <- num(haven::read_dta(file.path(Q, paste0("IND_", s), base, "Data", paste0(base, "_PC-GROUP.dta"))))
    same <- if (nrow(o)==nrow(n)) c(welfare=isTRUE(all.equal(sort(o$welfare), sort(n$welfare))), weight=isTRUE(all.equal(sort(o$weight), sort(n$weight))), order=isTRUE(all.equal(o$welfare, n$welfare))) else NA
    r <- o[, .(points=.N, sumw=sum(weight), mean=sum(welfare*weight)/sum(weight), gini=gini(welfare, weight)), by=area]
    r[, share := fifelse(area=="urban", ushare, 1-ushare)][, target := fifelse(area=="urban", g$urban, g$rural)]
    o[r, on="area", `:=`(w2=weight/i.sumw*i.share, m2=welfare/i.mean*i.target)]
    cat(v, "same numbers as the new file:", paste(names(same), same, collapse=", "), "\n"); print(r[, .(area, points, sum_weights=round(sumw,4), mean=round(mean,3), group_mean=round(target,3), gini=round(gini,4))])
    cat(sprintf("   national Gini, lower bound: scaled to the area means %.4f; as stored %.4f\n", gini(o$m2, o$w2), gini(o$welfare, o$w2)))
  } }
