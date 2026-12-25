#!/bin/bash
# Everything the post measures in Python, in about three minutes: bash measure.sh OUT LIBRARY.so LIBRARY_MANCER.so NIMPY_DOOR.so SUITE
# The libraries are library.sh's and the compiled nimpy_door.nim; SUITE is a checkout of
# data-apis/array-api-tests (commit a25c14f). Needs a Python with numpy 2.5.5, scipy 1.18.1,
# scikit-learn 1.10.0, pytest, pytest-xdist, pytest-json-report and hypothesis.
set -eu
here=$(cd "$(dirname "$0")" && pwd); mkdir -p "$1"; out=$(realpath "$1"); suite=$(realpath "$5")
export SCIPY_ARRAY_API=1 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
# the package three times: the C ABI, the C ABI with Arraymancer behind it, nimpy
for way in cabi:"$2" mancer:"$3" nimpy:"$4"; do
  p="$out/${way%%:*}/nimarray"; mkdir -p "$p"; cp "$here/../python/src/nimarray/__init__.py" "$p"
  if [ "${way%%:*}" = nimpy ]; then cp "$4" "$p/nimpy_door.so"
  else cp "$here/../python/src/nimarray/_ctypes_door.py" "$p"; cp "${way#*:}" "$p/libnimarray.so"; fi
done
learn=$(python -c "import os, sklearn; print(os.path.dirname(sklearn.__file__))")
files=$(cd "$learn" && grep -rl yield_namespace_device_dtype_combinations --include='test_*.py' .)
learns() {   # scikit-learn's own tests that take another library's arrays, on nimarray alone
  (cd "$learn" && env PYTHONPATH="$out/cabi:$here" $2 python -m pytest -p only_nimarray $files -k nimarray -q --tb=line -n 1 \
    -c /dev/null --rootdir="$learn" -p no:cacheprovider --disable-warnings --json-report \
    --json-report-file="$out/sklearn-$1.json" > "$out/sklearn-$1.txt" 2>&1) || true
}
learns plain A=1 & learns borrowed BORROW=1 & learns name "BORROW=1 NIMARRAY_KEEP_NAME=1" &
PYTHONPATH="$out/cabi" python "$here/estimators.py" "$out" &
wait
(cd "$suite" && PYTHONPATH="$out/cabi" ARRAY_API_TESTS_MODULE=nimarray python -m pytest array_api_tests -q --tb=line -n 3 \
  --max-examples=20 --hypothesis-seed=0 -p no:cacheprovider --disable-warnings --json-report \
  --json-report-file="$out/standard.json" > "$out/standard.txt" 2>&1) || true
(cd "$suite" && ARRAY_API_TESTS_MODULE=numpy python -m pytest array_api_tests/test_special_cases.py -q --tb=line -n 3 \
  --max-examples=20 --hypothesis-seed=0 -p no:cacheprovider --disable-warnings --json-report \
  --json-report-file="$out/standard-numpy.json" > "$out/standard-numpy.txt" 2>&1) || true
# the timings last, with nothing else running
PYTHONPATH="$out/cabi" python "$here/speed.py" "$out"
PYTHONPATH="$out/mancer" python "$here/speed.py" "$out" mancer
PYTHONPATH="$out/nimpy" python "$here/speed.py" "$out"
python "$here/collect.py" "$out" > "$here/../results.json"
