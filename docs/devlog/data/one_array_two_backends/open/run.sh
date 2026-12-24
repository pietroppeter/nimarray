#!/bin/sh
# The prototype of an open set of backends: run from this folder. It needs nim, node and nimony.
set -e
for t in "nim r --hints:off" "nim js --hints:off -d:nodejs -r" "nimony c -r"; do
  echo "== $t, the library's backends only"
  $t --path:lib main.nim
  echo "== $t, with the user's backend loud"
  $t --path:lib --path:user -d:nimarrayBackends=loud main.nim
done
nim c --hints:off -d:release -d:hand --path:lib -o:/tmp/b_hand bench.nim
nim c --hints:off -d:release --path:lib -o:/tmp/b_macro bench.nim
nim c --hints:off -d:release --path:lib --path:user -d:nimarrayBackends=loud -o:/tmp/b_open bench.nim
for b in hand macro open; do echo "$b: $(/tmp/b_$b) ns per add of 4 numbers"; done
