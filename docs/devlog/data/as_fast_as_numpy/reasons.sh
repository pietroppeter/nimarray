#!/bin/sh
# The experiments of the post *Is nimarray as fast as NumPy?*: one cause changed at a time, and the benchmark's own
# cases timed again at a million items. Writes reasons.json; run after tools/bench/run.py, which makes the Python.
#   sh docs/devlog/data/as_fast_as_numpy/reasons.sh
# Four builds of nimarray: `as it is`; `inline`, where one word lets the C compiler write the rounding to float32 into
# the loops; `in a row`, which also writes the loop of sqrt, floor and the others for items that follow each other; and
# `new processor`, the same built for processors with vectors of 256 bits. About three minutes.
set -eu
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../../../.."
work=$(mktemp -d)
flags="--hints:off --warnings:off -d:release --path:src --nimcache:cache"
for which in as_it_is inline in_a_row new_processor; do
  mkdir "$work/$which"
  cp -r "$root/src" "$root/tools/bench/bench.nim" "$here/masks.nim" "$work/$which/"
  if [ $which != as_it_is ]; then
    sed -i 's/^proc single\*(x: float): float32 =/proc single*(x: float): float32 {.inline.} =/' "$work/$which/src/nimarray/compat/single.nim"
    grep -q "float32 {.inline.} =" "$work/$which/src/nimarray/compat/single.nim"
  fi
  if [ $which = in_a_row ] || [ $which = new_processor ]; then
    python3 - "$work/$which/src/nimarray/backends/cpu.nim" <<'END'
import sys
text = open(sys.argv[1]).read()
at = text.index("    perFloatFunction(op):\n      pairs(")
open(sys.argv[1], "w").write(text[:at] + text[at:].replace("pairs(", "quickPairs(", 1))
END
  fi
  extra=""
  [ $which = new_processor ] && extra="--passC:-march=x86-64-v3"
  (cd "$work/$which" && nim c $flags $extra -o:bench bench.nim) &
done
wait
(cd "$work/as_it_is" && nim c $flags -o:masks masks.nim)
for pass in 1 2 3; do
  for which in as_it_is inline in_a_row new_processor; do
    for group in dtypes elementwise; do "$work/$which/bench" 1000000 $group 3 >> "$work/$which.txt"; done
    "$work/$which/bench" 100 product 3 >> "$work/$which.txt"
  done
  "$work/as_it_is/masks" >> "$work/masks_nim.txt"
  OPENBLAS_NUM_THREADS=1 "$root/build/bench/python/bin/python" "$here/masks.py" >> "$work/masks_numpy.txt"
done
python3 - "$work" > "$here/reasons.json" <<'END'
import json, sys
def fastest(name, field):
    out = {}
    for line in open(f"{sys.argv[1]}/{name}.txt"):
        parts = line.strip().split(" | ")
        out[parts[1 if field == 3 else 0]] = min(out.get(parts[1 if field == 3 else 0], 1e30), float(parts[field]))
    return {k: float(f"{v:.4g}") for k, v in out.items()}
out = {name.replace("_", " "): fastest(name, 3) for name in ["as_it_is", "inline", "in_a_row", "new_processor"]}
out |= {"masks nimarray": fastest("masks_nim", 1), "masks numpy": fastest("masks_numpy", 1)}
print('{\n "about": "Written by reasons.sh: nanoseconds an item, the fastest of nine rounds; the product has a side of 100.",')
print(",\n".join(f" {json.dumps(k)}: {json.dumps(v)}" for k, v in out.items()) + "\n}")
END
rm -r "$work"
