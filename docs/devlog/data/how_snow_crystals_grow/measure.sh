#!/bin/sh
# Times a step of Gravner and Griffeath's model (speed.nim) as C and as JavaScript on Node, and writes speed.json
# (microseconds, with the machine it ran on). Run it on a quiet machine:
#   sh docs/devlog/data/how_snow_crystals_grow/measure.sh [file]
# speed.json is the run of 25 December 2026 before the fix of pull request 225, speed_fixed.json the run after it.
set -eu
cd "$(dirname "$0")"
out=${1:-speed_fixed.json}
src=../../../../src
c=$(nim r -d:release --hints:off --warnings:off --path:$src speed.nim | tail -1)
js=$(nim js -d:release -d:nodejs --hints:off --warnings:off --path:$src -o:/tmp/snow_speed.js -r speed.nim | tail -1)
cat > $out <<EOF
{
  "about": "Microseconds for one step of Gravner and Griffeath's model on a floor of 97 by 97 tiles, and for its pieces. Written by measure.sh.",
  "machine": "$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(nproc) cores, $(uname -s)",
  "nim": "$(nim --version | head -1 | cut -d' ' -f4)",
  "node": "$(node --version)",
  "c": $c,
  "js": $js
}
EOF
cat $out
