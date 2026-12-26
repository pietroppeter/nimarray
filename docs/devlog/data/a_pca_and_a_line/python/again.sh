#!/bin/bash
# scikit-learn's own tests that take another library's arrays, run again on nimarray, now with its linear algebra: bash again.sh OUT
# The package, the C door and the pytest plugin are those of the post *nimarray for Python*; this folder adds what was missing then.
# Needs uv. Writes ../tests.json: how many passed, and what stopped the others.
set -eu
here=$(cd "$(dirname "$0")" && pwd); first=$(cd "$here/../../nimarray_for_python" && pwd); src=$(cd "$here/../../../../../src" && pwd)
mkdir -p "$1/nim" "$1/pkg/nimarray"; out=$(realpath "$1")
cp "$first/capi.nim" "$here/door.nim" "$out/nim"; cp "$first/door.nim" "$out/nim/first_door.nim"
cp "$first"/python/src/nimarray/*.py "$out/pkg/nimarray"; cat "$here/linalg.py" >> "$out/pkg/nimarray/__init__.py"
nim c --mm:arc -d:useMalloc -d:noSignalHandler -d:release --app:lib --hints:off --warnings:off --path:"$src" \
  --nimcache:"$out/cache" -o:"$out/pkg/nimarray/libnimarray.so" "$out/nim/capi.nim"
uv venv -q --clear --python 3.13 "$out/venv"
uv pip install -q --python "$out/venv" numpy==2.5.5 scipy==1.18.1 scikit-learn==1.10.0 pytest pytest-json-report
py="$out/venv/bin/python"
learn=$("$py" -c "import os, sklearn; print(os.path.dirname(sklearn.__file__))")
cd "$learn"
run() {   # NAME SETTING: the tests, with a setting of linalg.py
  env $2 SCIPY_ARRAY_API=1 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 PYTHONPATH="$out/pkg:$first/checks" "$py" -m pytest -p only_nimarray \
    $(grep -rl yield_namespace_device_dtype_combinations --include='test_*.py' .) -k nimarray -q --tb=short -c /dev/null --rootdir="$learn" \
    -p no:cacheprovider --disable-warnings --json-report --json-report-file="$out/$1.json" > "$out/$1.txt" 2>&1 || true
  tail -1 "$out/$1.txt"
}
run oneError ONE_KIND_OF_ERROR=1
run named A=1
"$py" - "$out" "$here/../tests.json" <<'P'
import json, sys
from collections import Counter
told = {"about": "scikit-learn 1.10.0's own tests on nimarray, with its linear algebra: when every error is a ValueError, and when a table without an inverse "
                 "has an error of its own; written by python/again.sh"}
for name in ("oneError", "named"):
    report = json.load(open(f"{sys.argv[1]}/{name}.json"))
    why = Counter()
    for t in report["tests"]:
        if t["outcome"] == "failed":
            crash = next(t[k]["crash"] for k in ("call", "setup") if t.get(k, {}).get("crash"))
            why[t["nodeid"].split("::")[1].split("[")[0] + ": " + crash["message"].split("\n")[0][:100]] += 1
    s = report["summary"]
    told[name] = {"passed": s.get("passed", 0), "failed": s.get("failed", 0), "skipped": s.get("skipped", 0),
                  "why": [{"what": w, "tests": n} for w, n in why.most_common()]}
json.dump(told, open(sys.argv[2], "w"), indent=1)
P
