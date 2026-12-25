#!/bin/sh
# Takes the timings of the post *An array nobody can name* and writes measured.json: bench.nim on
# nimarray at the commit below, the last one before the step, and on the src/ of this checkout,
# on C, on Nimony and on JavaScript (Node), and numpy_bench.py with uv. Built side by side, timed one
# after the other, about seven minutes. Then the
# programs of three earlier posts whose tape grew, into tape_growth.txt.
# Run by hand on a quiet machine: the page reads the files.
#   sh docs/devlog/data/an_array_nobody_can_name/measure.sh
set -eu
cd "$(dirname "$0")"
root="$(pwd)/../../../.."
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
commit=f959b42
flags="--hints:off --warnings:off -d:release"
work=$(mktemp -d)
mkdir "$work/before" "$work/after"
git -C "$root" archive $commit src | tar x -C "$work/before"
cp -r "$root/src" "$work/after/"
for which in before after; do
  # outside the repository, whose nim.cfg puts its own src/ on the path
  cp bench.nim "$work/$which/"
  sed 's/rounds\* = 9/rounds* = 3/' ../how_array_loops_get_fast/timing.nim > "$work/$which/timing.nim"
  (cd "$work/$which" && nim c $flags --path:src --nimcache:c -o:bench_c bench.nim) &
  (cd "$work/$which" && nim js $flags -d:nodejs --path:src --nimcache:js -o:bench.js bench.nim) &
done
wait
for which in before after; do
  (cd "$work/$which" && nimony c -d:release --path:src -o:bench_nimony bench.nim >/dev/null 2>&1) &
done
wait
# Six passes that take turns, so that a slow minute of the machine is nobody's: the fastest counts.
for pass in 1 2 3 4 5 6; do
  for which in before after; do
    "$work/$which/bench_c" > "$work/c_$which.$pass"
    "$work/$which/bench_nimony" > "$work/nimony_$which.$pass"
    node "$work/$which/bench.js" > "$work/js_$which.$pass"
  done
  uv run --quiet numpy_bench.py > "$work/numpy.$pass"
done
machine="$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')"
python3 - "$work" "$commit" "$machine" > measured.json <<'END'
import json, sys
work, commit, machine = sys.argv[1:]
def fastest(name):
    passes = [json.load(open(f"{work}/{name}.{k}"))["sizes"] for k in (1, 2, 3, 4, 5, 6)]
    return [{key: min(p[at][key] for p in passes) for key in row} for at, row in enumerate(passes[0])]
out = {"about": "Measured once by measure.sh on the machine named in `machine`. Nanoseconds per item, the "
                "fastest of eighteen rounds of at least 10 ms each, in six passes that take turns. Times move "
                "from machine to machine: read the ratios.", "machine": machine, "before": commit}
names = [f"{target}_{which}" for target in ("c", "nimony", "js") for which in ("before", "after")]
print("{\n" + ",\n".join(f"  {json.dumps(k)}: {json.dumps(v)}" for k, v in out.items()) + ",")
print(",\n".join(f'  "{name}": {{"sizes": {json.dumps(fastest(name))}}}' for name in names + ["numpy"]) + "\n}")
END
for post in game_of_life_on_an_array a_mandelbrot_set_broadcast a_sound_as_a_picture; do
  echo "# $post"
  (cd ../$post && nim r $flags --path:"$root/src" --nimcache:"$work/$post" -o:"$work/$post.exe" tape.nim)
done > tape_growth.txt
rm -rf "$work"
