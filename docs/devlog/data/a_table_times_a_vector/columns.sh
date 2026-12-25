#!/bin/bash
# From how many columns on the right a sum for each item stops paying, on C and in JavaScript, in about three minutes:
#   bash columns.sh BEFORE OUT        BEFORE: a checkout of nimarray before the step
# Writes OUT/columns.json. `sums` is the library with the choice taken out: a copy of src/ where `fewColumns` is so
# large that every product with enough rows keeps a sum for each item.
set -eu
here=$(cd "$(dirname "$0")" && pwd); root=$(cd "$here/../../../.." && pwd)
before=$(realpath "$1"); mkdir -p "$2"; out=$(realpath "$2"); cd "$out"
cp "$here/columns.nim" .
rm -rf sums && mkdir sums && cp -r "$root/src" sums/src
line='fewColumns = (when defined(js): 512 else: 6)'
grep -qF "$line" sums/src/nimarray/backends/cpu/product.nim || { echo "product.nim no longer says: $line"; exit 1; }
sed -i "s/$line/fewColumns = 1000000/" sums/src/nimarray/backends/cpu/product.nim
for way in before:"$before" after:"$root" sums:"$out/sums"; do
  nim c -d:release --hints:off --warnings:off --path:"${way#*:}/src" --nimcache:"$out/cache/c_${way%%:*}" -o:"columns_${way%%:*}" columns.nim &
  nim js -d:release -d:nodejs --hints:off --warnings:off --path:"${way#*:}/src" --nimcache:"$out/cache/j_${way%%:*}" -o:"columns_${way%%:*}.js" columns.nim &
done; wait
export OPENBLAS_NUM_THREADS=1
for pass in 1 2 3; do
  for table in "20000 20" "1000 500" "200 200"; do
    for way in before after sums; do
      ./columns_$way $table | sed "s/^/${way}_c | /"; node columns_$way.js $table | sed "s/^/${way}_js | /"
    done
    uv run -q --with numpy==2.5.5 python "$here/columns_numpy.py" $table | sed "s/^/numpy | /"
  done
done > columns.txt
python3 - columns.txt columns.json <<'PY'
import json, sys
best = {}
for line in open(sys.argv[1]):
    way, rows, columns, right, ns = [part.strip() for part in line.split("|")]
    key = (int(rows), int(columns), int(right))
    best.setdefault(key, {})[way] = min(best.get(key, {}).get(way, 1e30), float(ns))
json.dump({"about": "A table times a few columns, before the step, after it, and with a sum for each item whatever the columns (sums): "
                    "nanoseconds a multiplication, the best of three passes, one thread.",
           "products": [dict(rows=k[0], columns=k[1], right=k[2], **v) for k, v in best.items()]}, open(sys.argv[2], "w"), indent=1)
PY
echo done
