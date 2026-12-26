#!/bin/sh
# Times narry's loops on JavaScript and in WebAssembly beside numpy-ts, in Node and in Chromium, and writes measured.txt:
#   sh measure.sh        # from the repository's root; about eight minutes, with nothing else running
# numpy-ts comes from registry.npmjs.org into a scratch folder ($WORK); the browser is Playwright's Chromium.
# Every line is a process, or a page, of its own: timing several ways in one spoils the later ones.
set -e
here=docs/devlog/data/our_loops_in_webassembly
work=${WORK:-/tmp/narry-wasm}
mkdir -p "$work"
cp $here/package.json "$work/"
(cd "$work" && npm install --no-audit --no-fund >/dev/null)
export NODE_PATH="$work/node_modules:$NODE_PATH"
sh $here/build.sh "$work/plain.wasm"
sh $here/build.sh "$work/vectors.wasm" --passC:-msimd128
sh $here/heavy.sh "$work/heavy.wasm"
nim js -d:nodejs -d:release --hints:off --warnings:off --path:$here -d:narryBackends=wasm -d:heavyFile="$work/heavy.wasm" --nimcache:"$work/cache" -o:"$work/bench.js" $here/bench.nim
for case in "add 10" "add 1000" "add 1000000" "formula 1000" "formula 1000000" "exp 10" "exp 1000" "exp 1000000" \
            "sum 1000" "sum 1000000" "sort 1000" "sort 100000" "matmul 10" "matmul 100" "matmul 300" "step 100" "step 10000"; do
  for way in cpu wasm copies carried alone; do
    case "$case $way" in formula*copies|step*copies) ;; sort*carried|matmul*carried) echo "$case $way" ;; *carried) ;; *) echo "$case $way" ;; esac
  done
done > "$work/lines"
grep ' wasm$' "$work/lines" > "$work/lines-plain"
globally="$NODE_PATH:$(npm root -g)"
{
  echo "# machine | $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //') | $(nproc) cores"
  echo "# node | $(node --version)"
  echo "# nim | $(nim --version | head -1)"
  echo "# date | $(date -u +%Y-%m-%d)"
  for f in plain vectors heavy; do echo "# bytes | $f | $(wc -c < "$work/$f.wasm") | $(gzip -9c "$work/$f.wasm" | wc -c)"; done
  while read -r line; do NARRY_WASM="$work/vectors.wasm" node "$work/bench.js" $line 2>/dev/null | sed 's/^/node | /'; done < "$work/lines"
  while read -r line; do NARRY_WASM="$work/plain.wasm" node "$work/bench.js" $line 2>/dev/null | sed 's/^wasm/node | plain/'; done < "$work/lines-plain"
  NODE_PATH="$globally" node $here/browser.mjs "$work/bench.js" "$work/node_modules/numpy-ts" "$work/vectors.wasm" < "$work/lines" | sed '/^#/!s/^/browser | /'
  NODE_PATH="$globally" node $here/browser.mjs "$work/bench.js" "$work/node_modules/numpy-ts" "$work/plain.wasm" < "$work/lines-plain" | sed '/^#/d;s/^wasm/browser | plain/'
} > $here/measured.txt
