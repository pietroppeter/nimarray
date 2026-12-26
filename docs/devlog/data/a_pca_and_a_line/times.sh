#!/bin/sh
# Writes times.json: nanoseconds of the two models on C and on JavaScript, and of scikit-learn on the same shapes.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d)
nim c -d:release --hints:off --warnings:off -o:"$out/times" "$here/times.nim"
nim js -d:nodejs -d:release --hints:off --warnings:off -o:"$out/times.js" "$here/times.nim"
"$out/times" > "$out/nim.txt"
node "$out/times.js" > "$out/js.txt"
uv run "$here/theirs.py" --times > "$out/sklearn.txt"
python3 - "$here" "$out" <<'P'
import json, sys
here, out = sys.argv[1:]
run = {"about": "nanoseconds, the fastest round, one thread; written by times.sh"}
for who in ["nim", "js", "sklearn"]:
    run[who] = {}
    for line in open(f"{out}/{who}.txt"):
        name, n, ns = line.split()
        run[who].setdefault(name, {})[n] = float(ns)
json.dump(run, open(f"{here}/times.json", "w"), indent=1)
P
