#!/bin/sh
# Takes the timings of the post *Every loop over plain rows* and writes measured.json: bench.nim on
# nimarray at the commit below, the last one before the step, and on the src/ of this checkout, on C,
# on Nimony and on JavaScript (Node); the small arrays once more on C with -d:lto; numpy_bench.py with
# uv; and left.nim, plain loops that say what a change left out would have given.
# Built side by side, timed one after the other, about eight minutes, most of them the old JavaScript.
# Run by hand on a quiet machine: the page reads the file.
#   sh docs/devlog/data/every_loop_over_plain_rows/measure.sh
set -eu
cd "$(dirname "$0")"
root="$(pwd)/../../../.."
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
commit=3ea21cf
flags="--hints:off --warnings:off -d:release"
work=$(mktemp -d)
mkdir "$work/before" "$work/after"
git -C "$root" archive $commit src | tar x -C "$work/before"
cp -r "$root/src" "$work/after/"
for which in before after; do
  # outside the repository, whose nim.cfg puts its own src/ on the path
  cp bench.nim left.nim "$work/$which/"
  sed 's/rounds\* = 9/rounds* = 3/' ../how_array_loops_get_fast/timing.nim > "$work/$which/timing.nim"
  (cd "$work/$which" && nim c $flags --path:src --nimcache:c -o:bench_c bench.nim) &
  (cd "$work/$which" && nim js $flags -d:nodejs --path:src --nimcache:js -o:bench.js bench.nim) &
done
wait
for which in before after; do
  (cd "$work/$which" && nimony c -d:release --path:src -o:bench_nimony bench.nim >/dev/null 2>&1) &
done
(cd "$work/after" && nim c $flags -d:lto --path:src --nimcache:lto -o:bench_lto bench.nim && nim c $flags -o:left left.nim) &
wait
# Three passes that take turns, so that a slow minute of the machine is nobody's: the fastest counts.
for pass in 1 2 3; do
  for which in before after; do
    "$work/$which/bench_c" > "$work/c_$which.$pass"
    "$work/$which/bench_nimony" > "$work/nimony_$which.$pass"
    node "$work/$which/bench.js" > "$work/js_$which.$pass"
  done
  "$work/after/bench_lto" 1 > "$work/lto.$pass"
  "$work/after/bench_lto" 10 >> "$work/lto.$pass"
  "$work/after/left" > "$work/left.$pass"
  uv run --quiet numpy_bench.py > "$work/numpy.$pass"
done
machine="$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')"
python3 - "$work" "$commit" "$machine" > measured.json <<'END'
import json, sys
work, commit, machine = sys.argv[1:]
def fastest(name):
    out = {}
    for k in (1, 2, 3):
        for line in open(f"{work}/{name}.{k}"):
            size, rest = line.split(" ", 1)
            case, ns = rest.rsplit(" ", 1)
            row = out.setdefault(size, {})
            row[case] = min(row.get(case, 1e30), float(ns))
    return out
left = [json.load(open(f"{work}/left.{k}")) for k in (1, 2, 3)]
out = {"about": "Measured once by measure.sh on the machine named in `machine`. Nanoseconds per item (per call "
                "for the size 1), the fastest of nine rounds of at least 10 ms each, in three passes that take "
                "turns. Times move from machine to machine: read the ratios.", "machine": machine, "before": commit,
       "left": {key: min(one[key] for one in left) for key in left[0]}}
for name in ["c_before", "c_after", "nimony_before", "nimony_after", "js_before", "js_after", "lto", "numpy"]:
    out[name] = fastest(name)
print("{\n" + ",\n".join(f"  {json.dumps(k)}: {json.dumps(v)}" for k, v in out.items()) + "\n}")
END
rm -rf "$work"
