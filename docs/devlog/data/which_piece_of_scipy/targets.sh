#!/bin/sh
# Runs check.nim on the three targets and writes what each printed to targets/*.txt.
#   sh docs/devlog/data/which_piece_of_scipy/targets.sh
set -eu
cd "$(dirname "$0")"
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
root=$(cd ../../../.. && pwd)
work=/tmp/pieces_targets
# Nimony writes its nimcache beside the source: compile a copy, outside the repository, with the referee where check.nim looks for it.
here=$work/docs/devlog/data/which_piece_of_scipy
rm -rf $work && mkdir -p "$here" $work/tools targets && cp ./*.nim "$here" && cp "$root/tools/referee.nim" $work/tools/
nim r --hints:off --path:"$root/src" -o:$work/check check.nim > targets/nim.txt
nim js --hints:off -d:nodejs --path:"$root/src" -o:$work/check.js -r check.nim > targets/js.txt
(cd "$here" && nimony c -r --path:"$root/src" check.nim) > targets/nimony.txt
wc -l targets/*.txt
grep -l ERROR targets/*.txt || true
