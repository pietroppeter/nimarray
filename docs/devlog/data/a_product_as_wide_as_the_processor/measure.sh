#!/bin/bash
# Everything the post measures, in about ten minutes on a machine that does nothing else:
#   bash measure.sh OUT
# Writes OUT/measured.json: the product of two tables with the plain loops, with registers of four and of eight
# float64, and in NumPy on one thread, three passes with the ways taking turns. Needs nim, gcc and uv, and a
# processor with AVX-512 for the last column (without it, `eight` repeats `four`).
set -eu
here=$(cd "$(dirname "$0")" && pwd); root=$(cd "$here/../../../.." && pwd)
mkdir -p "$1"; out=$(realpath "$1"); cd "$out"
cp "$here/sweep.nim" .                 # outside the repository: its config.nims would put its own src first
nim c -d:release --hints:off --warnings:off --path:"$root/src" --nimcache:"$out/cache" -o:sweep sweep.nim
squares="8x8x8 12x12x12 16x16x16 24x24x24 32x32x32 48x48x48 64x64x64 100x100x100 200x200x200 400x400x400 1000x1000x1000 2000x2000x2000"
shapes="400x400x400T 1000x1000x1000T 1797x64x10 100000x20x8 12x500x500 8x500x500 500x500x12 500x8x500 500x2x500 20x20x2000 2000x20x20"
singles="float32 16x16x16 100x100x100 400x400x400 1000x1000x1000"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
for pass in 1 2 3; do
  for set in "$squares" "$shapes" "$singles"; do
    ./sweep $set | sed "s/^/ours | /"
    uv run -q --with numpy==2.5.5 python "$here/sweep_numpy.py" $set | sed "s/^/numpy | /"
  done
done > passes.txt
cpu=$(grep -m1 "model name" /proc/cpuinfo | cut -d: -f2 | xargs)
python3 - passes.txt measured.json "$cpu" "$(gcc --version | head -n 1)" "$(grep -c -m1 avx512f /proc/cpuinfo)" <<'PY'
import json, sys
best, order = {}, []
for line in open(sys.argv[1]):
    who, dtype, n, k, m, lies, *ns = [part.strip() for part in line.split("|")]
    key = (dtype.replace("dtFloat", "float"), int(n), int(k), int(m), lies)
    if key not in best:
        order.append(key)
        best[key] = {}
    names = ["plain", "four", "eight"] if who == "ours" else ["numpy"]
    for name, value in zip(names, ns):
        best[key][name] = min(best[key].get(name, 1e30), float(value))
json.dump({"about": "The product of two tables: nanoseconds a multiplication with the plain loops, with registers of four and of eight "
                    "float64 (twice as many float32), and in NumPy 2.5.5, one thread, the best of three passes of nine rounds.",
           "cpu": sys.argv[3], "gcc": sys.argv[4], "avx512": sys.argv[5] != "0",
           "products": [dict(dtype=k[0], n=k[1], k=k[2], m=k[3], lies=k[4], **best[k]) for k in order]},
          open(sys.argv[2], "w"), indent=1)
PY
echo "written: $out/measured.json"
