#!/bin/sh
# Asks the hard cases of every one and writes cases.json. A few seconds; run by hand.
#   sh docs/devlog/data/complex_numbers/cases.sh
set -eu
cd "$(dirname "$0")"
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
work=$(mktemp -d)
gcc -std=c11 -O1 -o "$work/c" cases.c -lm && "$work/c" > "$work/c.txt"
nim c --hints:off --warnings:off -d:release -o:"$work/nim" cases.nim && "$work/nim" > "$work/nim.txt"
nim js --hints:off --warnings:off -d:release -d:nodejs -o:"$work/js.js" cases.nim && node "$work/js.js" > "$work/js.txt"
cp cases.nim "$work/"   # Nimony writes its nimcache beside the source
(cd "$work" && nimony c -r cases.nim > nimony.txt)
uv run --quiet cases.py c="$work/c.txt" nim="$work/nim.txt" js="$work/js.txt" nimony="$work/nimony.txt"
rm -rf "$work"
