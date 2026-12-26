#!/bin/sh
# Times every library of bench.mjs and nimarray on every case, and writes measured.txt:
#   sh measure.sh [PASSES]        # from the repository's root; about twenty minutes for two passes
# It installs the libraries of package.json in a scratch folder (needs registry.npmjs.org), builds
# bench_nimarray.nim for JavaScript and for C, and runs each library, case and size in a process
# of its own, PASSES times. The post takes the fastest of the passes.
set -e
here=docs/devlog/data/array_libraries_in_javascript
work=${WORK:-/tmp/jsbench}
passes=${1:-2}
mkdir -p "$work"
cp $here/package.json $here/bench.mjs "$work/"
(cd "$work" && npm install --no-audit --no-fund >/dev/null)
nim js -d:nodejs -d:release --hints:off --warnings:off -o:"$work/bench_nimarray.cjs" $here/bench_nimarray.nim
nim c -d:release --hints:off --warnings:off --nimcache:"$work/cache" -o:"$work/bench_nimarray" $here/bench_nimarray.nim
out=$here/measured.txt
{
  echo "# machine | $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //') | $(nproc) cores"
  echo "# node | $(node --version)"
  echo "# nim | $(nim --version | head -1)"
  echo "# date | $(date -u +%Y-%m-%d)"
} > $out
for pass in $(seq $passes); do
  for case in add formula exp sum matmul; do
    if [ $case = matmul ]; then sizes="10 100 300"; else sizes="10 1000 1000000"; fi
    for size in $sizes; do
      for library in loop loop-array ndarray numjs numpy-ts stdlib mathjs ml-matrix tfjs-cpu tfjs-wasm jax-js; do
        (cd "$work" && node bench.mjs $library $case $size 5 2>/dev/null | tail -1) >> $out || echo "$library | $case | $size | failed | -" >> $out
      done
      node "$work/bench_nimarray.cjs" $case $size 5 >> $out
      "$work/bench_nimarray" $case $size 5 >> $out
    done
  done
done
