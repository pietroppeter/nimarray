#!/bin/sh
# Runs the tests on Nimony: the compiler of reference/PIN, built by tools/setup.sh.
#
#   sh tools/nimonytest.sh                      the tests (tests/all.nim)
#   sh tools/nimonytest.sh tools/difftest.nim   another program, by its path from the root
#   NIMONY_FLAGS=-d:nimarrayStop sh tools/nimonytest.sh   with more options for the compiler
#
# Nimony does not read config.nims or nim.cfg, so the path of the library is given here.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
command -v nimony >/dev/null 2>&1 ||
  { echo "ERROR nimony not found: run sh tools/setup.sh, or set NIMONY_HOME"; exit 2; }
program=${1:-tests/all.nim}
cd "$here/$(dirname "$program")"
nimony c -r ${NIMONY_FLAGS:-} --path:"$here/src" "$(basename "$program")"
