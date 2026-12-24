# bash turns.sh <folder with v2, 71a137b and 748bec3> : the checker's cases, each on its own store
S=$1; H=$(cd "$(dirname "$0")" && pwd); O=$(mktemp -d)
R() { Rscript --no-init-file $H/turns.R "$@" 2>&1; }
play() { n=$1; name=$2; shift 2; { st=$(mktemp -d)
 for x in "$@"; do IFS=: read -r code action value second <<< "$x"; R $S/$code $st $action $value $second; done
 echo "$n $name"; echo "    new stamp   $(R $S/v2 $st read | tail -1)"; echo "    old stamp   $(R $S/748bec3 $st read | tail -1)"; } > $O/$n.txt; }
play 1 "prune with mixed stamps, old clock back (true: 3 2)" v2:save:1:0 748bec3:save:2:6 748bec3:save:3:3 v2:prune:2 &
play 2 "keep two days, second save dated 5 days ago (2 must stay)" v2:save:1:0 v2:save:2:-432000 v2:prunedays:2 &
play 3 "old batch with notes reversed, good clocks (true: 3 2 1)" v2:save:1:1 748bec3:batch:2,3:2,3 &
play 4 "the same, then a new save (true: 4 3 2 1)" v2:save:1:1 748bec3:batch:2,3:2,3 v2:save:4:4 &
play 5 "unnumbered saves, clock back: query must stay 2" 71a137b:save:1:9 71a137b:save:2:3 &
play 6 "new batch reversed, clock back (true: 3 2 1)" v2:batch:1,2,3:9,5,3 &
play 7 "new saves, clock back, keep two (true: 3 2)" v2:save:1:9 v2:save:2:5 v2:save:3:3 v2:prune:2 &
play 8 "old then new, clock back, keep one (true: 3)" 748bec3:save:1:9 748bec3:save:2:12 v2:save:3:3 v2:prune:1 &
wait; cat $O/*.txt
