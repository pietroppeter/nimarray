#!/bin/sh
# Everything the post says about right answers, from the repository's root, after measure.sh has fetched numpy-ts:
#   sh check.sh        # about five minutes
# 1. closeness.txt: every case of the referee sent to numpy-ts, as it is and with its WebAssembly loops at every size.
# 2. memory.txt and views.txt.
# 3. the referee on the backend, the same two ways; then nimarray's whole test suite, at its default and at every size.
set -e
here=docs/devlog/data/a_backend_in_webassembly
work=${WORK:-/tmp/numpyts}
export NODE_PATH="$work/node_modules"
one() { name=$1; shift; nim js -d:nodejs --hints:off --warnings:off --path:$here -d:nimarrayBackends=numpyts --nimcache:"$work/cache-$name" -o:"$work/$name.js" "$@"; }
one close -d:numpytsEverything -d:numpytsCount -d:numpytsFrom=0 $here/closeness.nim
{
  echo "# function, dtype, what numpy-ts was asked, cases, wrong cases, farthest value in units in the last place, an example"
  node "$work/close.js" | sed 's/^/as it is\t/'
  KERNELS=all node "$work/close.js" | sed 's/^/WebAssembly at every size\t/'
} > $here/closeness.txt
{
  echo "# how | items | turns | the first answer outside WebAssembly | least free memory, MB | ns an item at the end"
  for how in sync breathe dispose; do
    node $here/memory.mjs $how 1000 40000 2>/dev/null
    node $here/memory.mjs $how 1000000 400 2>/dev/null
  done
} > $here/memory.txt
node $here/views.mjs > $here/views.txt
one referee tools/difftest.nim
one referee-all -d:numpytsFrom=0 tools/difftest.nim
echo "require('numpy-ts').wasmConfig.thresholdMultiplier = 0;" > "$work/kernels.cjs"
one suite tests/all.nim
one suite-all -d:numpytsFrom=0 tests/all.nim
{
  echo "the referee, at the default:";              node "$work/referee.js" | grep "conformance numpyts: "
  echo "the referee, numpy-ts at every size:";      node "$work/referee-all.js" | grep "conformance numpyts: "
  echo "the referee, WebAssembly at every size:";   node -r "$work/kernels.cjs" "$work/referee-all.js" | grep "conformance numpyts: "
  node "$work/suite.js" 2>/dev/null > "$work/suite.txt" &
  one=$!
  node "$work/suite-all.js" 2>/dev/null > "$work/suite-all.txt" || exit 1
  wait $one
  echo "nimarray's tests, at the default:";         tail -1 "$work/suite.txt"
  echo "nimarray's tests, numpy-ts at every size:"; tail -1 "$work/suite-all.txt"
} > $here/checked.txt
