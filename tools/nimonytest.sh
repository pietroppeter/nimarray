#!/bin/sh
# Runs the tests on Nimony: the compiler of reference/PIN, built by tools/setup.sh.
#
#   sh tools/nimonytest.sh
#
# Nimony does not read config.nims or nim.cfg, so the path of the library is given here.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
command -v nimony >/dev/null 2>&1 ||
  { echo "ERROR nimony not found: run sh tools/setup.sh, or set NIMONY_HOME"; exit 2; }
cd "$here/tests"
nimony c -r --path:"$here/src" all.nim
