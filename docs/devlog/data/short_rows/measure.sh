#!/bin/sh
# Takes the timings of the post *Short rows* and writes measured.json: bench.nim on narry at the commit below, the last one
# before the step, and on the src/ of this checkout, with gcc, with clang and in JavaScript (Node); the largest of each row in NumPy; and
# what each request of a fit took (profile.nim of the post *Where a fit spends its time*). About seven minutes on a quiet
# machine. It stops when an answer of the two versions differs. Run by hand: the page reads the file.
#   sh docs/devlog/data/short_rows/measure.sh
# It ran before the library got its new name, and the commit it starts from has the old one: run it on a checkout of 91a9dc6.
set -eu
cd "$(dirname "$0")"
here=$(pwd)
root=$(cd ../../../.. && pwd)
data=docs/devlog/data
commit=5a02060
work=$(mktemp -d)
flags="--hints:off --warnings:off -d:release --path:src --path:. --path:here"
mkdir "$work/before" "$work/after"
git -C "$root" archive $commit src examples | tar x -C "$work/before"
cp -r "$root/src" "$root/examples" "$work/after/"
for which in before after; do     # outside the repository, whose nim.cfg puts its own src/ on the path
  mkdir -p "$work/$which/$data"
  cp -r "$here/../where_a_fit_spends_its_time" "$here/../a_logistic_regression_like_scikit_learns" "$work/$which/$data/"
  ln -s "$data/where_a_fit_spends_its_time" "$work/$which/here"
  cp bench.nim ../how_array_loops_get_fast/timing.nim "$work/$which/"
  (cd "$work/$which" && nim c $flags --nimcache:gcc -o:bench_gcc bench.nim) &
  (cd "$work/$which" && nim c --cc:clang $flags --nimcache:clang -o:bench_clang bench.nim) &
  (cd "$work/$which" && nim js $flags -d:nodejs --nimcache:js -o:bench.js bench.nim) &
  wait
  (cd "$work/$which" && nim c $flags -d:narryBackends=watch --nimcache:profile -o:profile_c here/profile.nim) &
  (cd "$work/$which" && nim js $flags -d:nodejs -d:narryBackends=watch --nimcache:profilejs -o:profile.js here/profile.nim) &
  wait
done
for program in ./bench_gcc ./bench_clang "node bench.js"; do
  for which in before after; do (cd "$work/$which" && $program check > check); done
  cmp "$work/before/check" "$work/after/check"
done
for pass in 1 2 3; do     # passes that take turns, so that a slow minute of the machine is nobody's
  for which in before after; do
    (cd "$work/$which" && ./bench_gcc > "$work/gcc_$which.$pass" && ./bench_clang > "$work/clang_$which.$pass" && node bench.js > "$work/js_$which.$pass")
  done
  OMP_NUM_THREADS=1 uv run --quiet numpy_bench.py > "$work/numpy.$pass"
done
for which in before after; do
  (cd "$work/$which" && ./profile_c 10000 > "$work/profile_c_$which" && node profile.js 10000 > "$work/profile_js_$which")
done
machine="$(nproc) cores of a virtual machine, $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ //'), $(uname -sm), $(date -u +'%d %B %Y')"
python3 - "$work" "$commit" "$machine" > "$work/measured.json" <<'END'
import json, sys
work, commit, machine = sys.argv[1:]
def fastest(name):
    out = {}
    for k in (1, 2, 3):
        for line in open(f"{work}/{name}.{k}"):
            case, ns = line.rsplit("|", 1)
            out[case] = min(out.get(case, 1e30), float(ns))
    return out
out = {"about": "Measured once by measure.sh on the machine named in `machine`. Nanoseconds a number, the fastest of nine rounds of "
                "10 ms in three passes that take turns; and the lines of profile.nim. Times move from machine to machine: read the ratios.",
       "machine": machine, "before": commit}
for name in ["gcc_before", "gcc_after", "clang_before", "clang_after", "js_before", "js_after", "numpy"]:
    out[name] = fastest(name)
for name in ["profile_c_before", "profile_c_after", "profile_js_before", "profile_js_after"]:
    out[name] = open(f"{work}/{name}").read().splitlines()
print("{\n" + ",\n".join(f"  {json.dumps(k)}: {json.dumps(v)}" for k, v in out.items()) + "\n}")
END
mv "$work/measured.json" measured.json
rm -rf "$work"
