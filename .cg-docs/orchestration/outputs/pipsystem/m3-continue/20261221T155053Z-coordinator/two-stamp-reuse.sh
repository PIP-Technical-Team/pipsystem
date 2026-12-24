#!/bin/sh
# Driver for two-stamp-reuse.R (separate R processes, invented data only).
#   BASE: pipdata source at 97507a8 with the new test helper
#         (helper-dependency-fixtures.R of feat/hash-method-v2).
#   NEW:  pipdata checkout on feat/hash-method-v2.
#   L:    library holding stamp built from feat/hash-r-version-free.
#   WORK: empty scratch folder; phase A stores go in WORK/new, and a copy
#         for the control run (today's stamp) in WORK/control.
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
: "${BASE:?}" "${NEW:?}" "${L:?}" "${WORK:?}"
mkdir -p "$WORK/new" "$WORK/tmp"
export TMPDIR="$WORK/tmp" L
R="Rscript --no-init-file $HERE/two-stamp-reuse.R"
WORK="$WORK/new" PHASE=A PKG="$BASE" $R
cp -R "$WORK/new" "$WORK/control"
status=0
WORK="$WORK/control" CONTROL=1 PHASE=B PKG="$BASE" $R || status=1
WORK="$WORK/new" PHASE=B PKG="$NEW" $R || status=1
# The forced run must add the same versions (by store and file) as control.
WORK="$WORK" Rscript --no-init-file -e '
w <- Sys.getenv("WORK")
same <- identical(
  readRDS(file.path(w, "control", "forced-added.rds")),
  readRDS(file.path(w, "new", "forced-added.rds"))
)
cat(if (same) "PASS" else "FAIL",
    "forced run adds the same versions as the control\n")
quit(status = if (same) 0L else 1L)
' || status=1
exit $status
