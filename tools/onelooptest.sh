#!/bin/sh
# Runs the library's own tests on Nimony as if every one of them asked for one loop (`oneLoop()`, decision
# 0062): the plugin then reads all their formulas, and every answer has to stay what it was. It works on a
# copy: the tests in the repository are not changed.
#
#   sh tools/onelooptest.sh
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
command -v nimony >/dev/null 2>&1 ||
  { echo "ERROR nimony not found: run sh tools/setup.sh, or set NIMONY_HOME"; exit 2; }
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
(cd "$here" && git ls-files tests tools formulas reference examples docs/data | tar c -T -) | tar x -C "$work"
cd "$work"
files=$(grep -lE '^import nimarray$' tests/test_*.nim formulas/formulas.nim)
[ "$(echo "$files" | wc -l)" -ge 15 ] || { echo "ERROR too few tests import nimarray on a line of its own"; exit 1; }
for file in $files; do sed -i 's/^import nimarray$/import nimarray, nimarray\/oneloop\noneLoop()/' "$file"; done
cd tests
nimony c -r -d:nimarrayCountLoops --path:"$here/src" all.nim
