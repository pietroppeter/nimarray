#!/bin/bash
# Builds bench.nim for each backend and for both ways to lay the table, runs them one after the other, and writes what they print
# to times-<label>.txt. On a quiet machine, about five minutes. It ran twice in the cloud: the page takes the better of the two.
#   bash docs/devlog/data/rays_through_a_glass_ball/measure.sh cloud
set -eu
label=$1
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../../.." && pwd)
work=$(mktemp -d)
cd "$root"
build() { # name, then the command and the flags
  name=$1; shift
  "$@" --hints:off --warnings:off -d:danger --nimcache:"$work/nc-$name" -o:"$work/$name" "$here/bench.nim"
}
sh tools/arraymancer.sh --version > /dev/null      # fetches Arraymancer once, before two builds want it
sh tools/gpu.sh --flags > /dev/null
build cpu nim c --path:src &
build cpu-row nim c --path:src -d:rayIsARow &
build arraymancer sh tools/arraymancer.sh c & wait
build arraymancer-row sh tools/arraymancer.sh c -d:rayIsARow & wait
if [ "$(uname -s)" = Darwin ]; then
  build gpu sh tools/gpu.sh c
  others="gpu"
else
  build arraymancer4 sh tools/arraymancer.sh c -d:openmp &
  build arraymancer4-row sh tools/arraymancer.sh c -d:openmp -d:rayIsARow &
  build js.js nim js -d:nodejs --path:src & wait
  others="arraymancer4 arraymancer4-row"
fi
{
  if [ "$(uname -s)" = Darwin ]; then echo "machine | $(sysctl -n machdep.cpu.brand_string), $(sysctl -n hw.ncpu) cores"
  else echo "machine | $(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //')"; fi
  for name in cpu cpu-row arraymancer arraymancer-row $others; do
    echo "built | $name"; "$work/$name"
  done
  if [ -f "$work/js.js" ]; then echo "built | javascript, Node $(node --version)"; node "$work/js.js"; fi
} | tee "$here/times-$label.txt"
rm -rf "$work"
