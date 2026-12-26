#!/bin/sh
# Times one picture with measure.nim, on C and in JavaScript on Node, and writes measured.txt: target | narry, ms | a loop over pixels, ms
#   sh docs/devlog/data/what_is_a_shader/measure.sh
set -eu
cd "$(dirname "$0")"
work=$(mktemp -d)
{
  echo "C | $(nim c -d:release --hints:off --warnings:off --nimcache:$work/c -o:$work/m -r measure.nim | tail -1)"
  echo "JavaScript | $(nim js -d:release -d:nodejs --hints:off --warnings:off --nimcache:$work/js -o:$work/m.js -r measure.nim | tail -1)"
} > measured.txt
rm -rf "$work"
cat measured.txt
