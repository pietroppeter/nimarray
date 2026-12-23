#!/bin/sh
# Tries two of the libraries of the post on the three targets nimarray is built for: Nim 2
# (native), Nim's JavaScript backend, and Nimony. Writes what happened to experiments.json.
#
#     sh experiments.sh DIR OUT.json
#
# DIR holds the clones (see collect.py). Needs nim, nimony and node on the PATH, and a BLAS
# library for the first matrix product; the second is told of one that does not exist, to show
# what a program does when the library is missing where it runs.
set -u
R=$(cd "$1" && pwd); OUT=$(cd "$(dirname "$2")" && pwd)/$(basename "$2"); W=$(mktemp -d); cd "$W"
P="--path:$R/mratsim_Arraymancer/src --path:$R/SciNim_nimblas --path:$R/SciNim_nimlapack --path:$R/SciNim_nimcuda --path:$R/planetis-m_manu"
cat > am.nim <<'N'
import arraymancer/tensor
let a = [[1.0, 2.0], [3.0, 4.0]].toTensor
echo a +. 1.0
echo a.sum
N
cat > ammul.nim <<'N'
import arraymancer/tensor
let a = [[1.0, 2.0], [3.0, 4.0]].toTensor
echo a * a
N
cat > mn.nim <<'N'
import manu
let m = matrix(2, @[1.0, 3.0, 2.0, 4.0])
echo m * m
N
first=1; printf '{"about": "Written by experiments.sh: each try, whether it worked, and the line that says why not.",\n "nim": "%s", "nimony": "%s",\n "tries": [\n' \
  "$(nim --version | head -1 | sed 's/Nim Compiler Version \([0-9.]*\).*/\1/')" "$(nimony --version 2>&1 | head -1 | cut -d' ' -f1)" > "$OUT"
try() { # library, target, command...
  lib=$1; target=$2; shift 2
  start=$(date +%s.%N)
  if timeout 300 "$@" > log.txt 2>&1; then ok=true; else ok=false; fi
  secs=$(echo "$(date +%s.%N) $start" | awk '{printf "%.1f", $1 - $2}')
  why=""
  [ $ok = false ] && why=$(grep -m1 -E 'Error|could not load|Unhandled|unhandled' log.txt | sed "s|$R/||g; s|.*/nimony/||; s|^\.\./\.\./||" | cut -c1-200 | sed 's/\\/\\\\/g; s/"/\\"/g')
  [ $first = 1 ] || printf ',\n' >> "$OUT"; first=0
  printf '  {"library": "%s", "target": "%s", "ok": %s, "seconds": %s, "why": "%s"}' "$lib" "$target" $ok "$secs" "$why" >> "$OUT"
  echo "$lib on $target: ok=$ok $why"
}
try Arraymancer "Nim 2, native" nim c --hints:off --warnings:off $P -r am.nim
try Arraymancer "Nim 2, JavaScript" nim js --hints:off --warnings:off $P -d:nodejs -r am.nim
try Arraymancer "Nimony" nimony c $P am.nim
try "Arraymancer, a matrix product" "Nim 2, native, with the system's BLAS" nim c --hints:off --warnings:off $P -r ammul.nim
try "Arraymancer, a matrix product" "Nim 2, native, told of a BLAS that is not there" nim c --hints:off --warnings:off $P -d:blas=notthere -r ammul.nim
try manu "Nim 2, native" nim c --hints:off --warnings:off $P -r mn.nim
try manu "Nim 2, JavaScript" nim js --hints:off --warnings:off $P -d:nodejs -r mn.nim
try manu "Nimony" nimony c $P mn.nim
printf '\n ]\n}\n' >> "$OUT"
rm -rf "$W"
