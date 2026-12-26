#!/bin/sh
# Writes the timings of the post: sh measure.sh BEFORE AFTER OUT, where BEFORE and AFTER are two src/ folders of narry (the first of
# commit f95d6df). Milliseconds a call, the best of many, each function in a program of its own. About a minute.
set -e
before=$(realpath "$1"); after=$(realpath "$2"); out=$(realpath "$3"); here=$(realpath "$(dirname "$0")")
work=$(mktemp -d); cp "$here/bench.nim" "$work/"; cd "$work"
flags="--hints:off --warnings:off --skipParentCfg:on -d:release"
for way in before after; do
  eval src=\$$way
  nim c $flags --path:"$src" --nimcache:c_$way -o:c_$way.run bench.nim &
  nim js $flags -d:nodejs --path:"$src" --nimcache:js_$way -o:js_$way.js bench.nim &
done
wait
for round in 1 2; do
  for f in qr eigh eigvalsh svd svdvals eig eigvals solve cholesky rfft; do
    for way in before after; do
      echo "js|$way|$(node js_$way.js $f 200)"
      echo "c|$way|$(./c_$way.run $f 200)"
    done
  done
done > "$out"
