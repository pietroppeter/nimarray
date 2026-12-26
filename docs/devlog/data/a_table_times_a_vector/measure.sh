#!/bin/bash
# Everything the post measures but the columns (columns.sh), in about half an hour on a machine that does nothing else:
#   bash measure.sh BEFORE OUT        BEFORE: a checkout of nimarray before the step (commit 5f0b6f4's parent on main)
# Writes OUT/measured.json (the thin products, before and after, with gcc, with clang and in JavaScript, beside NumPy),
# OUT/fit_before.json and OUT/fit_after.json (a fit of scikit-learn's, with the scripts of the post What a backend brings)
# and says whether every bit of the answers stayed (bits.nim). Needs nim, gcc, clang, node and uv.
set -eu
here=$(cd "$(dirname "$0")" && pwd); root=$(cd "$here/../../../.." && pwd)
before=$(realpath "$1"); mkdir -p "$2"; out=$(realpath "$2"); cd "$out"
cp "$here/thin.nim" "$here/bits.nim" "$root"/docs/devlog/data/nimarray_for_python/{capi,door}.nim .          # outside the repository: its config.nims would put its own src first
tables=("float64 100000 20" "float64 100000 3" "float64 10000 200" "float64 1000 1000" "float64 100 100" "float64 20 20"
        "float32 100000 20" "int32 100000 20")
build() { nim "$1" -d:release --hints:off --warnings:off --path:"$2/src" --nimcache:"$out/cache/$3" -o:"$out/$3" $4 "$5.nim"; }
for when in before after; do
  src=$root; [ $when = before ] && src=$before
  build c "$src" thin_${when}_gcc "" thin & build c "$src" thin_${when}_clang --cc:clang thin &
  build js "$src" thin_${when}.js -d:nodejs thin & build c "$src" bits_$when "" bits & wait
  nim c --mm:arc -d:useMalloc -d:noSignalHandler -d:release --app:lib --hints:off --warnings:off --path:"$src/src" \
    --nimcache:"$out/cache/lib_$when" -o:"$out/lib_$when.so" capi.nim
  p="$out/package_$when/nimarray"; mkdir -p "$p"
  cp "$root"/docs/devlog/data/nimarray_for_python/python/src/nimarray/{__init__,_ctypes_door}.py "$p"; cp "$out/lib_$when.so" "$p/libnimarray.so"
done
./bits_before > bits_before.txt; ./bits_after > bits_after.txt
cmp bits_before.txt bits_after.txt
nim c -d:release --cc:clang --hints:off --warnings:off --path:"$root/src" --nimcache:"$out/cache/bits_clang" -o:bits_clang bits.nim
nim js -d:release -d:nodejs --hints:off --warnings:off --path:"$root/src" --nimcache:"$out/cache/bits_js" -o:bits_after.js bits.nim
./bits_clang | cmp - bits_before.txt; node bits_after.js | cmp - bits_before.txt
bits="$(wc -l < bits_after.txt) lines of $(head -n 1 bits_after.txt | wc -w | awk '{print $1 - 3}') products each"; echo "every bit is the same: $bits"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 SCIPY_ARRAY_API=1
python="uv run -q --with numpy==2.5.5 --with scipy==1.18.1 --with scikit-learn==1.10.0 --with threadpoolctl python"
# three passes, a table at a time, before and after in turn: the machine is shared, and the best of the three is kept
for pass in 1 2 3; do
  for table in "${tables[@]}"; do
    for way in before_gcc after_gcc before_clang after_clang; do ./thin_$way $table | sed "s/^/$way | /"; done
    for way in before after; do node thin_$way.js $table | sed "s/^/${way}_js | /"; done
    $python "$here/thin_numpy.py" $table | sed "s/^/numpy | /"
  done
done > passes.txt
cpu=$(grep -m1 "model name" /proc/cpuinfo | cut -d: -f2 | xargs)
$python - passes.txt measured.json "$bits" "$cpu" "$(gcc --version | head -n 1)" "$(clang --version | head -n 1)" "$(node --version)" <<'PY'
import json, sys
best = {}
for line in open(sys.argv[1]):
    way, dtype, rows, columns, product, ns = [part.strip() for part in line.split("|")]
    key = (dtype, int(rows), int(columns), product)
    best.setdefault(key, {})[way] = min(best.get(key, {}).get(way, 1e30), float(ns))
json.dump({"about": "Thin products before and after the step: nanoseconds a multiplication, the best of three passes, one thread.",
           "bits": sys.argv[3], "cpu": sys.argv[4], "gcc": sys.argv[5], "clang": sys.argv[6], "node": sys.argv[7],
           "products": [dict(dtype=k[0], rows=k[1], columns=k[2], product=k[3], **v) for k, v in best.items()]},
          open(sys.argv[2], "w"), indent=1)
PY
theirs="$root/docs/devlog/data/what_a_backend_brings"
for pass in 1 2; do for when in before after; do
  PYTHONPATH="$out/package_$when" $python "$theirs/thin.py" cpu "thin_${when}_$pass.json"
  PYTHONPATH="$out/package_$when" $python "$theirs/same_path.py" cpu "fit_${when}_$pass.json"
done; done
$python - <<'PY'
import json
for when in ("before", "after"):
    runs = [json.load(open(f"fit_{when}_{p}.json")) for p in (1, 2)]
    thin = [json.load(open(f"thin_{when}_{p}.json")) for p in (1, 2)]
    best = runs[0]
    for fit, other in zip(best["fits"], runs[1]["fits"]):
        for name in ("numpy_compiled_ms", "numpy_same_path_ms", "nimarray_ms"):
            fit[name] = min(fit[name], other[name])
        again = {e["name"]: e["ms"] for e in other["inside"]}
        for e in fit["inside"]:
            e["ms"] = min(e["ms"], again.get(e["name"], e["ms"]))
    best["about"] = "LogisticRegression of scikit-learn on nimarray and on NumPy, one thread: the best of two runs of same_path.py."
    best["products"] = [{"name": a["name"], "numpy_ms": min(a["numpy_ms"], b["numpy_ms"]), "nimarray_ms": min(a["nimarray_ms"], b["nimarray_ms"])}
                        for a, b in zip(thin[0]["products"], thin[1]["products"])]
    json.dump(best, open(f"fit_{when}.json", "w"), indent=1)
PY
echo done
