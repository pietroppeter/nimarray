#!/bin/sh
# Times indexing before this step, after it and in NumPy, two runs each, one after the other: writes
# timings.tsv beside this file. Run it alone from the repository's root: sh docs/devlog/data/a_write_that_is_not_lost/measure.sh
set -e
here=docs/devlog/data/a_write_that_is_not_lost
before=57072f6
old=$(mktemp -d)
git worktree add -q "$old/tree" "$before"
mkdir -p "$old/tree/$here"
cp "$here/bench.nim" "$old/tree/$here/"
# in the old checkout, so that its own nim.cfg and src are the ones used
(cd "$old/tree" && nim c -d:release --hints:off --path:src -o:"$old/before" --nimcache:"$old/c1" "$here/bench.nim")
nim c -d:release --hints:off --path:src -o:"$old/after" --nimcache:"$old/c2" "$here/bench.nim"
: > "$here/timings.tsv"
for run in 1 2; do
  "$old/before" | sed "s/^/before	$run	/" >> "$here/timings.tsv"
  "$old/after" | sed "s/^/after	$run	/" >> "$here/timings.tsv"
  uv run -q "$here/bench_numpy.py" | sed "s/^/numpy	$run	/" >> "$here/timings.tsv"
done
git worktree remove --force "$old/tree"
rm -r "$old"
