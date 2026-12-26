#!/bin/bash
# Runs check.nim on Nim, in JavaScript and on Nimony, and writes what each prints to targets.txt (about a minute; needs Node and
# the Nimony that tools/setup.sh builds).
#   bash docs/devlog/data/rays_through_a_glass_ball/targets.sh
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../../.." && pwd)
work=$(mktemp -d)
cd "$root"
(nim r --hints:off --warnings:off --path:src --nimcache:"$work/c" "$here/check.nim" 2>&1 | sed 's/^/Nim | /' > "$work/1") &
(nim js --hints:off --warnings:off -d:nodejs --path:src -o:"$work/check.js" "$here/check.nim" && node "$work/check.js" 2>&1 | sed 's/^/JavaScript | /' > "$work/2") &
(mkdir "$work/ny" && cp "$here"/{tracer,plain,check}.nim "$work/ny" && cd "$work/ny" &&
  "${NIMONY_HOME:-$HOME/.local/nimony}/bin/nimony" c -r --path:"$root/src" check.nim 2>&1 | grep -E '^(the |light|glass|check)' | sed 's/^/Nimony | /' > "$work/3") &
wait
cat "$work/1" "$work/2" "$work/3" | tee "$here/targets.txt"
rm -rf "$work"
