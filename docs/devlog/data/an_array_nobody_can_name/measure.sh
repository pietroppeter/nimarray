#!/bin/sh
# Takes the timings of the post *An array nobody can name* and writes measured.json: bench.nim on
# nimarray at the commit below, the last one before the step, and on the src/ of this checkout,
# on C, on Nimony and on JavaScript (Node), and numpy_bench.py with uv. Built side by side, timed one
# after the other, about two minutes. Then lend.nim, whose lines go in lend.txt.
# Run by hand on a quiet machine: the page reads the files.
#   sh docs/devlog/data/an_array_nobody_can_name/measure.sh
set -eu
cd "$(dirname "$0")"
here=$(pwd)
root="$here/../../../.."
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
commit=f959b42
flags="--hints:off --warnings:off -d:release"
work=$(mktemp -d)
mkdir "$work/before" "$work/after"
git -C "$root" archive $commit src | tar x -C "$work/before"
cp -r "$root/src" "$work/after/"
for which in before after; do
  # outside the repository, whose nim.cfg puts its own src/ on the path
  cp bench.nim lend.nim ../how_array_loops_get_fast/timing.nim "$work/$which/"
  (cd "$work/$which" && nim c $flags --path:src --nimcache:c -o:bench_c bench.nim) &
  (cd "$work/$which" && nim js $flags -d:nodejs --path:src --nimcache:js -o:bench.js bench.nim) &
done
wait
for which in before after; do
  (cd "$work/$which" && nimony c -d:release --path:src -o:bench_nimony bench.nim >/dev/null 2>&1) &
done
wait
{
  echo '{'
  echo '  "about": "Measured once by measure.sh on the machine named in `machine`. Nanoseconds per item, the fastest of nine rounds of at least 10 ms each. Times move from machine to machine: read the ratios.",'
  echo "  \"machine\": \"$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')\","
  echo "  \"before\": \"$commit\","
  for which in before after; do
    echo "  \"c_$which\": $("$work/$which/bench_c"),"
    echo "  \"nimony_$which\": $("$work/$which/bench_nimony"),"
    echo "  \"js_$which\": $(node "$work/$which/bench.js"),"
  done
  echo "  \"numpy\": $(uv run --quiet numpy_bench.py)"
  echo '}'
} > measured.json
python3 -c "import json; json.load(open('measured.json'))"
rm -rf "$work"
