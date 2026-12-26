#!/bin/sh
# Times nimarray on its own backend, on numpy-ts, and numpy-ts alone, in Node and in Chromium, and writes measured.txt:
#   sh measure.sh        # from the repository's root; about three minutes, with nothing else running
# numpy-ts comes from registry.npmjs.org into a scratch folder ($WORK); the browser is Playwright's Chromium.
# Every line is a process, or a page, of its own: timing several ways in one spoils the later ones.
set -e
here=docs/devlog/data/a_backend_in_webassembly
work=${WORK:-/tmp/numpyts}
mkdir -p "$work"
cp $here/package.json "$work/"
(cd "$work" && npm install --no-audit --no-fund >/dev/null)
export NODE_PATH="$work/node_modules:$NODE_PATH"
nim js -d:release --hints:off --warnings:off --path:$here -d:nimarrayBackends=numpyts --nimcache:"$work/cache" -o:"$work/bench.js" $here/bench.nim
for case in "add 10" "add 1000" "add 10000" "add 1000000" "formula 1000" "formula 1000000" "exp 10" "exp 1000" "exp 1000000" \
            "sum 1000" "sum 1000000" "sort 1000" "sort 100000" "matmul 10" "matmul 100" "matmul 300" "step 100" "step 10000"; do
  for way in cpu numpyts alone; do echo "$case $way"; done
done > "$work/lines"
{
  echo "# machine | $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //') | $(nproc) cores"
  echo "# node | $(node --version)"
  echo "# nim | $(nim --version | head -1)"
  echo "# date | $(date -u +%Y-%m-%d)"
  while read -r line; do node "$work/bench.js" $line 2>/dev/null | sed 's/^/node | /'; done < "$work/lines"
  NODE_PATH="$NODE_PATH:$(npm root -g)" node $here/browser.mjs "$work/bench.js" "$work/node_modules/numpy-ts" < "$work/lines" | sed '/^#/!s/^/browser | /'
} > $here/measured.txt
