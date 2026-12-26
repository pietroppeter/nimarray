#!/bin/sh
# What the post says about right answers and about memory, from the repository's root, after measure.sh has compiled the files:
#   sh check.sh        # about twelve minutes; writes checked.txt and memory.txt
set -e
here=docs/devlog/data/our_loops_in_webassembly
work=${WORK:-/tmp/narry-wasm}
one() { name=$1; shift; nim js -d:nodejs --hints:off --warnings:off --path:$here -d:narryBackends=wasm --nimcache:"$work/cache-$name" -o:"$work/$name.js" "$@"; }
export NARRY_WASM="$work/vectors.wasm"
one referee tools/difftest.nim
one memory $here/memory.nim
{
  for f in plain vectors; do echo "referee, $f:"; NARRY_WASM="$work/$f.wasm" node "$work/referee.js" | grep "conformance wasm\|^ERROR" || true; done
  files=0; good=0
  for f in $(grep -o "test_[a-z0-9_]*" tests/all.nim | sort -u); do
    files=$((files + 1))
    one $f tests/$f.nim
    if node "$work/$f.js" > "$work/$f.txt" 2>&1; then good=$((good + 1)); else echo "$f fails: $(grep -m1 'Error:\|ERROR' "$work/$f.txt" | cut -c1-200)"; fi
  done
  echo "test files: $good of $files pass"
} > $here/checked.txt
{
  echo "# how | items | turns | answers given back at the end | MB of WebAssembly at the end | what went wrong"
  for line in "sync 1000 100000" "sync 1000000 400" "sync 1000000 1000" "breathe 1000 20000" "breathe 1000000 1000" "now 1000 100000" "now 1000000 1000"; do
    node "$work/memory.js" $line
  done
} > $here/memory.txt
