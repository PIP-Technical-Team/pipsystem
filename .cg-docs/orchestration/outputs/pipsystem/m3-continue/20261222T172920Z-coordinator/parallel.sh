# Same 20 saved files, new stamp, split over several R processes at once.
# Usage: sh parallel.sh <pipsystem folder> <test folder> <library with new stamp>
cd "$1" || exit 1
for workers in 4 10; do
  sleep 90   # let the Mac forget what it just read
  each=$((20 / workers)); from=1; begin=$(date +%s)
  while [ $from -le 20 ]; do
    Rscript --vanilla ".cg-docs/orchestration/outputs/pipsystem/m3-continue/20261222T172920Z-coordinator/planner-timing.R" plan "$2" $from:$((from + each - 1)) "$workers-processes" "$3" &
    from=$((from + each))
  done
  wait
  echo "$workers processes | wall time with two plans each: $(($(date +%s) - begin)) s"
done
